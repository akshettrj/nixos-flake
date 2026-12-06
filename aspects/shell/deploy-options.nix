# Shared by the NixOS graph (aspects/shell/options.nix, so hosts can set it)
# and the Home Manager graph (aspects/shell/home/deploy, which consumes it).
{ lib, ... }: {
    options.biryani.shells.deploy = {
        iets.enable = lib.mkEnableOption ''
            iets (a Rust re-implementation of the Nix client) for the config
            deploy commands. Their `--iets` flag builds the configuration with
            iets instead of nix; without this option the flag fails'';
    };
}
