"""Publish Bluetooth battery levels that BlueZ does not know about.

Each source knows how to read one kind of device. The levels are registered as
BlueZ battery providers, so BlueZ exposes them as org.bluez.Battery1, which
Waybar, bluetoothctl and others read natively.

To support another kind of device, add a source to SOURCES.
"""

import asyncio
import logging
import os
import socket
import struct
import time
from pathlib import Path

from dbus_fast import BusType, Message, MessageType, PropertyAccess
from dbus_fast.aio import MessageBus
from dbus_fast.service import ServiceInterface, dbus_property

POLL_SECONDS = float(os.environ.get("BLUETOOTH_BATTERY_POLL_SECONDS", "120"))
RETRY_SECONDS = 15
SETTLE_SECONDS = 3
IO_TIMEOUT_SECONDS = 5

BLUEZ = "org.bluez"
DEVICE_IFACE = "org.bluez.Device1"
BATTERY_IFACE = "org.bluez.Battery1"
MANAGER_IFACE = "org.bluez.BatteryProviderManager1"
OBJECT_ROOT = "/in/akshettrj/bluetooth_battery"

POWER_SUPPLY = Path("/sys/class/power_supply")

# "excelpoint" in ASCII. The rest of the advertised UUID holds the product ID.
SPEAKER_UUID_PREFIX = "65786365-6c70-6f69-6e74-2e04ff07"
CONTROL_SERVICE = bytes.fromhex("657863656c706f696e742e636f6d0000")
CONTROL_WRITE = bytes.fromhex("657863656c706f696e742e636f6d0002")
CONTROL_NOTIFY = bytes.fromhex("657863656c706f696e742e636f6d0001")

DEVICE_INFO_QUERY = bytes.fromhex("aa1100")
DEVICE_INFO_REPLY = bytes.fromhex("aa12")
BATTERY_TOKEN = 0x44
CHARGING_FLAG = 0x80

ATT_PSM = 31
ATT_ERROR = 0x01
ATT_FIND_BY_TYPE_VALUE = 0x06
ATT_READ_BY_TYPE = 0x08
ATT_WRITE = 0x12
ATT_NOTIFICATION = 0x1B
PRIMARY_SERVICE = 0x2800
CHARACTERISTIC = 0x2803

log = logging.getLogger("bluetooth-battery")


class ReadError(Exception):
    """The device could not be queried."""


def parse_battery(frame):
    """Return the battery percentage in a device-info frame, or None."""
    # aa 12 <length> 00 <token> <value...>
    if len(frame) < 6 or frame[:2] != DEVICE_INFO_REPLY:
        return None
    if frame[4] != BATTERY_TOKEN:
        return None
    percentage = frame[5] & ~CHARGING_FLAG
    return percentage if percentage <= 100 else None


class AttClient:
    """The few ATT requests needed to talk to the speaker."""

    def __init__(self, address):
        self._sock = socket.socket(
            socket.AF_BLUETOOTH, socket.SOCK_SEQPACKET, socket.BTPROTO_L2CAP
        )
        self._sock.settimeout(IO_TIMEOUT_SECONDS)
        try:
            self._sock.connect((address, ATT_PSM))
        except OSError:
            self._sock.close()
            raise

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self._sock.close()

    def _receive(self, deadline):
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            raise ReadError("timed out")
        self._sock.settimeout(remaining)
        pdu = self._sock.recv(1024)
        if not pdu:
            raise ReadError("connection closed")
        return pdu

    def _request(self, pdu):
        """Send a request and return its response, or None on an ATT error."""
        self._sock.send(pdu)
        deadline = time.monotonic() + IO_TIMEOUT_SECONDS
        while True:
            response = self._receive(deadline)
            if response[0] == pdu[0] + 1:
                return response
            if response[0] == ATT_ERROR and response[1] == pdu[0]:
                return None

    def find_service(self, uuid):
        response = self._request(
            struct.pack(
                "<BHHH", ATT_FIND_BY_TYPE_VALUE, 1, 0xFFFF, PRIMARY_SERVICE
            )
            + uuid[::-1]
        )
        if response is None:
            raise ReadError("control service not found")
        return struct.unpack_from("<HH", response, 1)

    def characteristics(self, start, end):
        """Map characteristic UUID to value handle within a service."""
        found = {}
        while start <= end:
            response = self._request(
                struct.pack("<BHHH", ATT_READ_BY_TYPE, start, end, CHARACTERISTIC)
            )
            if response is None:
                break
            size = response[1]
            for offset in range(2, len(response), size):
                handle, _, value = struct.unpack_from("<HBH", response, offset)
                found[response[offset + 5:offset + size][::-1]] = value
                start = handle + 1
        return found

    def write(self, handle, value):
        if self._request(struct.pack("<BH", ATT_WRITE, handle) + value) is None:
            raise ReadError(f"write to handle {handle} rejected")

    def send_write(self, handle, value):
        """Write without waiting, so no notification is lost meanwhile."""
        self._sock.send(struct.pack("<BH", ATT_WRITE, handle) + value)

    def notifications(self, handle):
        deadline = time.monotonic() + IO_TIMEOUT_SECONDS
        while True:
            pdu = self._receive(deadline)
            if pdu[0] == ATT_NOTIFICATION:
                if struct.unpack_from("<H", pdu, 1)[0] == handle:
                    yield pdu[3:]


def read_jbl_battery(address):
    """Query a connected speaker. Blocks for a few seconds at most."""
    with AttClient(address) as att:
        handles = att.characteristics(*att.find_service(CONTROL_SERVICE))
        try:
            write, notify = handles[CONTROL_WRITE], handles[CONTROL_NOTIFY]
        except KeyError as error:
            raise ReadError("control characteristics not found") from error
        # The notification switch (CCCD) directly follows the value handle.
        att.write(notify + 1, b"\x01\x00")
        att.send_write(write, DEVICE_INFO_QUERY)
        for frame in att.notifications(notify):
            percentage = parse_battery(frame)
            if percentage is not None:
                return percentage
    raise ReadError("no battery in reply")


class JblSource:
    """JBL (Harman) speakers, which answer a vendor "device info" query.

    The query runs over ATT on the classic Bluetooth link that already carries
    the audio, so no BLE scan is needed.
    """

    name = "JBL"

    @staticmethod
    def supports(address, uuids):
        return any(uuid.startswith(SPEAKER_UUID_PREFIX) for uuid in uuids)

    @staticmethod
    def read(address):
        return read_jbl_battery(address)


class HidSource:
    """Keyboards and mice whose battery only the kernel HID driver sees."""

    name = "HID"

    @staticmethod
    def _capacity(address):
        return POWER_SUPPLY / f"hid-{address.lower()}-battery" / "capacity"

    @classmethod
    def supports(cls, address, uuids):
        return cls._capacity(address).exists()

    @classmethod
    def read(cls, address):
        try:
            return int(cls._capacity(address).read_text())
        except ValueError as error:
            raise ReadError("invalid capacity") from error


SOURCES = (JblSource, HidSource)


class BatteryProvider(ServiceInterface):
    def __init__(self, device, percentage, source):
        super().__init__("org.bluez.BatteryProvider1")
        self._device = device
        self._percentage = percentage
        self._source = source

    def update(self, percentage):
        if percentage != self._percentage:
            self._percentage = percentage
            self.emit_properties_changed({"Percentage": percentage})

    @dbus_property(access=PropertyAccess.READ)
    def Device(self) -> "o":
        return self._device

    @dbus_property(access=PropertyAccess.READ)
    def Percentage(self) -> "y":
        return self._percentage

    @dbus_property(access=PropertyAccess.READ)
    def Source(self) -> "s":
        return self._source


class Daemon:
    def __init__(self, bus):
        self._bus = bus
        self._wake = asyncio.Event()
        self._providers = {}  # device path -> (adapter path, provider)

    async def _call(self, path, interface, member, signature="", body=()):
        reply = await self._bus.call(
            Message(
                destination=BLUEZ,
                path=path,
                interface=interface,
                member=member,
                signature=signature,
                body=list(body),
            )
        )
        if reply.message_type == MessageType.ERROR:
            raise RuntimeError(f"{member}: {reply.error_name} {reply.body}")
        return reply.body

    def _on_message(self, message):
        if (
            message.message_type == MessageType.SIGNAL
            and message.member == "PropertiesChanged"
            and message.body[0] == DEVICE_IFACE
            and "Connected" in message.body[1]
        ):
            self._wake.set()

    async def _watch_connections(self):
        self._bus.add_message_handler(self._on_message)
        await self._bus.call(
            Message(
                destination="org.freedesktop.DBus",
                path="/org/freedesktop/DBus",
                interface="org.freedesktop.DBus",
                member="AddMatch",
                signature="s",
                body=[
                    f"type='signal',sender='{BLUEZ}',"
                    "interface='org.freedesktop.DBus.Properties',"
                    f"member='PropertiesChanged',arg0='{DEVICE_IFACE}'"
                ],
            )
        )

    async def _supported_devices(self):
        """Map connected device path to (adapter path, address, source)."""
        (objects,) = await self._call(
            "/", "org.freedesktop.DBus.ObjectManager", "GetManagedObjects"
        )
        supported = {}
        for path, interfaces in objects.items():
            device = interfaces.get(DEVICE_IFACE)
            if not device or not device["Connected"].value:
                continue
            if BATTERY_IFACE in interfaces and path not in self._providers:
                continue  # BlueZ already knows this battery.
            address = device["Address"].value
            uuids = device["UUIDs"].value if "UUIDs" in device else []
            for source in SOURCES:
                if source.supports(address, uuids):
                    supported[path] = (device["Adapter"].value, address, source)
                    break
        return supported

    @staticmethod
    def _root(device):
        return f"{OBJECT_ROOT}/{device.rsplit('/', 1)[1]}"

    async def _publish(self, device, adapter, percentage, source):
        if device in self._providers:
            self._providers[device][1].update(percentage)
            return
        # One provider per device: BlueZ reads the whole tree on registration.
        root = self._root(device)
        provider = BatteryProvider(device, percentage, source)
        self._bus.export(f"{root}/battery", provider)
        try:
            await self._call(
                adapter, MANAGER_IFACE, "RegisterBatteryProvider", "o", [root]
            )
        except RuntimeError:
            self._bus.unexport(f"{root}/battery", provider)
            raise
        self._providers[device] = (adapter, provider)

    async def _withdraw(self, device):
        adapter, provider = self._providers.pop(device)
        root = self._root(device)
        try:
            await self._call(
                adapter, MANAGER_IFACE, "UnregisterBatteryProvider", "o", [root]
            )
        except RuntimeError as error:
            log.warning("%s", error)
        self._bus.unexport(f"{root}/battery", provider)

    async def _refresh(self):
        """Bring BlueZ up to date. Returns False if a device did not answer."""
        supported = await self._supported_devices()
        for device in self._providers.keys() - supported.keys():
            await self._withdraw(device)
        complete = True
        for device, (adapter, address, source) in supported.items():
            try:
                percentage = await asyncio.to_thread(source.read, address)
            except (OSError, ReadError) as error:
                log.warning("%s: %s", address, error)
                complete = False
                continue
            log.info("%s: %d%% (%s)", address, percentage, source.name)
            await self._publish(device, adapter, percentage, source.name)
        return complete

    async def run(self):
        await self._watch_connections()
        while True:
            self._wake.clear()
            complete = await self._refresh()
            try:
                await asyncio.wait_for(
                    self._wake.wait(), POLL_SECONDS if complete else RETRY_SECONDS
                )
                await asyncio.sleep(SETTLE_SECONDS)
            except TimeoutError:
                pass


async def main():
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    bus = await MessageBus(bus_type=BusType.SYSTEM).connect()
    await Daemon(bus).run()


if __name__ == "__main__":
    asyncio.run(main())
