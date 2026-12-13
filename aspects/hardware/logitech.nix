{ config, lib, ... }: {
    options.biryani.hardware.logitech = {
        enable = lib.mkOption {
            type = lib.types.bool;
            description = "Enable OpenLogi, a local-first configurator for Logitech HID++ peripherals (button remaps, DPI, SmartShift).";
        };

        package = lib.mkOption {
            type = lib.types.package;
            description = "OpenLogi package providing the CLI, desktop app, udev rules and background agent.";
        };
    };

    config =
        let
            biryani_logitech = config.biryani.hardware.logitech;
        in
        lib.mkIf biryani_logitech.enable {
            # Installs the package and its udev rules (uaccess on hidraw,
            # uinput and Logitech mouse event nodes).
            programs.openlogi = {
                enable = true;
                package = biryani_logitech.package;
            };

            # Load uinput at boot so the agent's virtual input device is
            # available without relying on on-demand module autoloading.
            hardware.uinput.enable = true;

            # The GUI and CLI talk to openlogi-agent, which the nixpkgs module
            # ships but does not start; run it with the graphical session.
            systemd.packages = [ biryani_logitech.package ];
            systemd.user.services.openlogi-agent.wantedBy = [ "graphical-session.target" ];
        };
}
