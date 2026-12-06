# Shared helpers for the config deploy commands. default.nix prepends this to
# each command's script; every command must define `usage`.

CONFIG_FLAKE="${CONFIG_FLAKE:-$HOME/.config/nixos-flake}"

# What builds the configuration: "nix" (default) or "iets" (--iets).
# iets 0.3.0 cannot evaluate every config here yet (IFD through
# builtins.path, fetchTree without narHash), so it stays opt-in.
evaluator="nix"

die_usage() {
    usage >&2
    exit 2
}

require_value() {
    if (($# < 2)); then die_usage; fi
}

# Parses one leading flag that every deploy command accepts. Sets
# `flag_shift` to the number of arguments consumed (0: not a shared flag).
parse_shared_flag() {
    flag_shift=0
    case "${1:-}" in
        --iets) evaluator="iets"; flag_shift=1 ;;
        --nix) evaluator="nix"; flag_shift=1 ;;
        -h | --help) usage; exit 0 ;;
    esac
}

require_iets() {
    if [ -z "${IETS_BIN:-}" ]; then
        echo "error: iets is not enabled on this host (biryani.shells.deploy.iets.enable)" >&2
        exit 1
    fi
}

# Builds "$CONFIG_FLAKE#<attr>" with the selected evaluator and links the
# result at <out_link>.
# Usage: build_config <attr> <out_link> [extra nix/iets args...]
build_config() {
    local attr="$1" out_link="$2"
    shift 2
    case "$evaluator" in
        nix)
            nom build "$@" --out-link "$out_link" "$CONFIG_FLAKE#$attr"
            ;;
        iets)
            require_iets
            "$IETS_BIN" build "$@" --out-link "$out_link" "$CONFIG_FLAKE#$attr" >/dev/null
            ;;
    esac
}

# Sets `out_link` to a throwaway out-link, removed on exit, for results only
# needed until they are activated (activation registers its own GC root).
# Not called via $(...): the EXIT trap must belong to the main shell.
make_temp_out_link() {
    out_link_dir="$(mktemp -d)"
    trap 'rm -rf "$out_link_dir"' EXIT
    out_link="$out_link_dir/result"
}

home_attr() {
    echo "homeConfigurations.\"$1\".activationPackage"
}

nixos_attr() {
    echo "nixosConfigurations.\"$1\".config.system.build.toplevel"
}
