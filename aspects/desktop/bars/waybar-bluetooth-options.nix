# Imported into both the NixOS and Home Manager graphs.
{ lib, ... }: {
    options.biryani.programs.bars.waybar.bluetooth.device_preference = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [ "JBL Flip 7" ];
        description = "Bluetooth device aliases that come first in the Waybar module, in cycle order.";
    };
}
