usage() {
    echo "usage: nh-switch [--iets|--nix] [nh os switch args...]"
}

while (($#)); do
    parse_shared_flag "$@"
    ((flag_shift)) || break
    shift "$flag_shift"
done

case "$evaluator" in
    nix)
        exec nh os switch "$CONFIG_FLAKE" "$@"
        ;;
    iets)
        # nh activates a prebuilt store path as is (and still shows its diff).
        make_temp_out_link
        build_config "$(nixos_attr "$(uname -n)")" "$out_link"
        nh os switch "$out_link" "$@"
        ;;
esac
