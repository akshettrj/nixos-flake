# Shared by the NixOS graph (aspects/shell/options.nix, so hosts can set it)
# and the Home Manager graph (aspects/shell/home/deploy, which consumes it).
{ lib, ... }: {
    options.biryani.shells.deploy = {
        iets.enable = lib.mkEnableOption ''
            iets (a Rust re-implementation of the Nix client) for the config
            deploy commands. When enabled they build the configuration with
            iets by default (`--nix` opts out per run); when disabled they use
            nix and their `--iets` flag fails'';
    };
}
