# Config deploy commands: nh-switch, hm-switch, nixos-remote, hm-remote.
#
# Each command is `lib.sh`, its extra helper files, then its own `<name>.sh`,
# packaged as a standalone script so every shell (bash, zsh, fish, nushell)
# gets the same implementation. Add a command by dropping a `<name>.sh` here
# and listing it in `commands` with the helpers it needs.
{
    config,
    inputs,
    lib,
    pkgs,
    ...
}:
let
    biryani_deploy = config.biryani.shells.deploy;

    iets = inputs.iets.packages.${pkgs.stdenv.hostPlatform.system}.default;

    # command name -> helper files sourced between lib.sh and <name>.sh
    commands = {
        nh-switch = [ ];
        hm-switch = [ ];
        nixos-remote = [ ./remote.sh ];
        hm-remote = [ ./remote.sh ];
    };

    mkCommand =
        name: helpers:
        pkgs.writeShellApplication {
            inherit name;
            # Empty when iets is disabled; lib.sh's require_iets reports that.
            runtimeEnv.IETS_BIN = lib.optionalString biryani_deploy.iets.enable (lib.getExe iets);
            text = lib.concatMapStringsSep "\n" builtins.readFile ([ ./lib.sh ] ++ helpers ++ [ ./${name}.sh ]);
        };
in
{
    imports = [ ../../deploy-options.nix ];

    config.home.packages =
        lib.mapAttrsToList mkCommand commands ++ lib.optional biryani_deploy.iets.enable iets;
}
