# Waybar module: show one connected Bluetooth device, and cycle between them.
#
# From the environment:
#   DEVICE_PREFERENCE  JSON list of device aliases that come first
#   REFRESH_SIGNAL     RTMIN offset that makes Waybar run "status" again

state_file="${XDG_RUNTIME_DIR:?}/waybar-bluetooth-device"

# Print {powered, devices: [{address, alias, battery}]}, in cycle order.
bluetooth_state() {
    busctl call org.bluez / org.freedesktop.DBus.ObjectManager GetManagedObjects --json=short |
        jq -c --argjson preference "$DEVICE_PREFERENCE" '
            [.data[0][]] as $objects
            | {
                powered: any($objects[]; ."org.bluez.Adapter1".Powered.data == true),
                devices: [
                    $objects[]
                    | select(."org.bluez.Device1".Connected.data == true)
                    | {
                        address: ."org.bluez.Device1".Address.data,
                        alias: ."org.bluez.Device1".Alias.data,
                        battery: ."org.bluez.Battery1".Percentage.data
                    }
                ]
                | sort_by(
                    .alias as $alias
                    | ($preference | index($alias)) // ($preference | length),
                    $alias,
                    .address
                )
            }'
}

selected() {
    cat "$state_file" 2>/dev/null || true
}

status() {
    local state
    state="$(bluetooth_state 2>/dev/null)" || state='{"powered":false,"devices":[]}'
    # A selected device that is no longer connected falls back to the first one.
    jq -c --arg selected "$(selected)" '
        def describe: (.alias | @html) + (if .battery == null then "" else " \(.battery)%" end);
        .devices as $devices
        | (first($devices[] | select(.address == $selected)) // $devices[0]) as $current
        | if .powered | not then
            {text: "󰂲", tooltip: "Bluetooth is off", class: "off"}
        elif $current == null then
            {text: "󰂯", tooltip: "No device connected", class: "on"}
        else
            {
                text: "󰂱  \($current | describe)",
                tooltip: (
                    $devices
                    | map(if .address == $current.address then "<b>\(describe)</b>" else describe end)
                    | join("\n")
                ),
                class: "connected"
            }
        end' <<<"$state"
}

# Select the device that is $1 places after the current one.
cycle() {
    local address
    address="$(bluetooth_state | jq -r --arg selected "$(selected)" --argjson step "$1" '
        [.devices[].address] as $addresses
        | ($addresses | length) as $count
        | if $count == 0 then
            empty
        else
            $addresses[((($addresses | index($selected)) // 0) + $step + $count) % $count]
        end')"
    [ -n "$address" ] || return 0
    printf '%s' "$address" >"$state_file"
    pkill -RTMIN+"$REFRESH_SIGNAL" waybar || true
}

case "${1:-status}" in
    status) status ;;
    next) cycle 1 ;;
    prev) cycle -1 ;;
    *)
        echo "usage: bluetooth-cycler {status|next|prev}" >&2
        exit 1
        ;;
esac
