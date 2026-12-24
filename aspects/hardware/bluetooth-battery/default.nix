{
    config,
    lib,
    pkgs,
    ...
}:
{
    options.biryani.hardware.bluetooth.battery_bridge.enable =
        lib.mkEnableOption "publishing battery levels that BlueZ misses (JBL speakers, HID keyboards)";

    config =
        let
            biryani_bt = config.biryani.hardware.bluetooth;

            bluetooth_battery = pkgs.writers.writePython3Bin "bluetooth-battery" {
                libraries = [ pkgs.python3Packages.dbus-fast ];
                # F821: dbus-fast reads D-Bus type codes from annotations.
                flakeIgnore = [
                    "E501"
                    "F821"
                    "W503"
                ];
            } (builtins.readFile ./bluetooth_battery.py);
        in
        lib.mkIf (biryani_bt.enable && biryani_bt.battery_bridge.enable) {
            systemd.services.bluetooth-battery = {
                description = "Publish Bluetooth battery levels to BlueZ";
                # Not bluetooth.service: that is already running during a switch, so
                # it would not start this until the next boot.
                wantedBy = [ "bluetooth.target" ];
                after = [ "bluetooth.service" ];
                # BlueZ forgets registered providers when it restarts.
                bindsTo = [ "bluetooth.service" ];
                partOf = [ "bluetooth.service" ];
                serviceConfig = {
                    ExecStart = lib.getExe bluetooth_battery;
                    Restart = "on-failure";
                    RestartSec = 10;

                    DynamicUser = true;
                    CapabilityBoundingSet = "";
                    NoNewPrivileges = true;
                    PrivateDevices = true;
                    ProtectHome = true;
                    ProtectSystem = "strict";
                    RestrictAddressFamilies = [
                        "AF_UNIX"
                        "AF_BLUETOOTH"
                    ];
                };
            };
        };
}
