usage() {
    echo "usage: nixos-remote [--iets|--nix] [--no-cache] [-j jobs] [-u user] [-r remote_host] <boot|build|switch> <target_configuration> [nixos-rebuild args...]"
}

while (($#)); do
    parse_remote_flag "$@"
    ((flag_shift)) || break
    shift "$flag_shift"
done

if (($# < 2)); then die_usage; fi

action="$1"
target_configuration="$2"
shift 2

target_host="$remote_user@${remote_host:-$target_configuration}"

case "$evaluator" in
    nix)
        nixos-rebuild "$action" \
            "${nix_args[@]}" \
            --target-host "$target_host" \
            --sudo \
            --flake "$CONFIG_FLAKE#$target_configuration" \
            "$@" 2>&1 | nom
        ;;
    iets)
        # Build to ./result like `nixos-rebuild build`, then let nixos-rebuild
        # copy and activate the prebuilt closure without evaluating again.
        build_config "$(nixos_attr "$target_configuration")" result "${nix_args[@]}"
        if [ "$action" = "build" ]; then exit 0; fi
        nixos-rebuild "$action" \
            "${nix_args[@]}" \
            --target-host "$target_host" \
            --sudo \
            --store-path "$(readlink -f result)" \
            "$@"
        ;;
esac
