{
    config,
    lib,
    pkgs,
    ...
}:
{
    options.biryani.hardware.printing_3d = {
        enable = lib.mkEnableOption "3D printer tooling (slicers and LAN printer discovery)";

        slicers = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ pkgs.orca-slicer ];
            defaultText = "[ pkgs.orca-slicer ]";
            description = "Slicer packages to install system-wide, e.g. `pkgs.orca-slicer` and `pkgs.bambu-studio`.";
        };

        lan_discovery = {
            enable = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = ''
                    Open the UDP ports that printers advertise themselves on so
                    slicers can find them on the local network. Bambu Lab
                    printers send SSDP NOTIFY packets to these ports; control
                    (MQTT/FTPS) and the camera stream are outbound, so nothing
                    else needs opening.
                '';
            };

            udp_ports = lib.mkOption {
                type = lib.types.listOf lib.types.port;
                default = [
                    1990
                    2021
                ];
                description = "UDP ports opened for printer discovery.";
            };
        };
    };

    config =
        let
            biryani_printing_3d = config.biryani.hardware.printing_3d;
        in
        lib.mkIf biryani_printing_3d.enable {
            environment.systemPackages = biryani_printing_3d.slicers;

            networking.firewall.allowedUDPPorts = lib.mkIf biryani_printing_3d.lan_discovery.enable biryani_printing_3d.lan_discovery.udp_ports;
        };
}
