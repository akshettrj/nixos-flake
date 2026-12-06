usage() {
    echo "usage: hm-switch [--iets|--nix] [home-manager switch args...]"
}

while (($#)); do
    parse_shared_flag "$@"
    ((flag_shift)) || break
    shift "$flag_shift"
done

case "$evaluator" in
    nix)
        home-manager switch --flake "$CONFIG_FLAKE" "$@" |& nom
        ;;
    iets)
        # The configuration home-manager itself would pick: user@host.
        make_temp_out_link
        build_config "$(home_attr "${USER:-$(id -un)}@$(uname -n)")" "$out_link"
        "$(readlink -f "$out_link")/activate"
        ;;
esac
