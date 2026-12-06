# Flags and state of the *-remote commands, included after lib.sh.

# Extra settings forwarded to every nix/iets invocation (--no-cache, -j).
nix_args=()
remote_user="${USER:-$(id -un)}"
remote_host=""

# parse_shared_flag plus the remote flags; same `flag_shift` contract.
parse_remote_flag() {
    parse_shared_flag "$@"
    if ((flag_shift)); then return; fi
    case "${1:-}" in
        -j | --max-jobs)
            require_value "$@"
            nix_args+=(--option max-jobs "$2")
            flag_shift=2
            ;;
        --no-cache)
            nix_args+=(--option narinfo-cache-negative-ttl 0)
            flag_shift=1
            ;;
        -u | --user)
            require_value "$@"
            remote_user="$2"
            flag_shift=2
            ;;
        -r | --remote | --host | --remote-host)
            require_value "$@"
            remote_host="$2"
            flag_shift=2
            ;;
    esac
}
