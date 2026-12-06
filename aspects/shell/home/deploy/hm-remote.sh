usage() {
    echo "usage: hm-remote [--iets|--nix] [--no-cache] [-j jobs] [-u user] [-r remote_host] <configuration> [home_configuration]"
    echo "example: hm-remote --no-cache -j 8 raspi"
}

while (($#)); do
    parse_remote_flag "$@"
    ((flag_shift)) || break
    shift "$flag_shift"
done

if (($# < 1)); then die_usage; fi

target_configuration="$1"
home_configuration="${2:-}"

if [[ "$target_configuration" == *@* ]]; then
    remote_user="${target_configuration%@*}"
    target_configuration="${target_configuration#*@}"
fi

home_configuration="${home_configuration:-$remote_user@$target_configuration}"
target_host="$remote_user@${remote_host:-$target_configuration}"

build_config "$(home_attr "$home_configuration")" result "${nix_args[@]}"
nix "${nix_args[@]}" --log-format internal-json -v copy --to "ssh://$target_host" ./result |& nom --json
# shellcheck disable=SC2029 # the store path is resolved locally on purpose
ssh "$target_host" "$(readlink -f result)/activate"
