{
    description = "My NixOS & Home Manager configurations";

    nixConfig = {
        extra-substituters = [
            "https://propheci.cachix.org"
            "https://watgbridge.cachix.org"
            "https://nix-community.cachix.org"
            "https://hyprland.cachix.org"
            "https://helix.cachix.org"
            "https://wezterm.cachix.org"
            "https://cache.numtide.com"
        ];

        extra-trusted-public-keys = [
            "propheci.cachix.org-1:CwV87KMySX+rhW88NhTx2hRzdNltV497nhXvWswFGDc="
            "watgbridge.cachix.org-1:KSfgmbSBvXQTpUnoCj21vST7zgwpy3SbNfk0/nesR1Y="
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
            "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
            "wezterm.cachix.org-1:kAbhjYUC9qvblTE+s7S+kl5XM1zVa4skO+E/1IDWdH0="
            "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
    };

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.05";
        nixpkgs-master.url = "github:nixos/nixpkgs";
        # Temporary: nixos-unstable-small lands security fixes ahead of
        # nixos-unstable (PHP2Shell, CVE-2026-109618/109619; NGINX2Root,
        # CVE-2026-123007 and friends). Drop once
        # nixos-unstable ships PHP >= 8.4.27 and nginx >= 1.30.7.
        nixpkgs-unstable-small.url = "github:nixos/nixpkgs/nixos-unstable-small";

        flake-parts.url = "github:hercules-ci/flake-parts";

        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        disko.url = "github:nix-community/disko";
        nixos-hw.url = "github:NixOS/nixos-hardware";

        wallpapers = {
            url = "github:Propheci/wallpapers";
            flake = false;
        };

        hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
        hyprland-plugins = {
            # Pinned to the commit whose "chase Hyprland" state matches our
            # Hyprland git snapshot (2026-07-02): it uses the new window/monitor
            # state API our compositor has, but still the pre-move
            # managers/animation header path. The v0.55.0 tag is too old (uses the
            # removed m_windows) and main is too new (needs a relocated header).
            # `follows` builds the plugins against our exact compositor for ABI parity.
            url = "github:hyprwm/hyprland-plugins/71b8953d7d92dbebe87a6ff9895bdd30e7495873";
            inputs.hyprland.follows = "hyprland";
        };
        hyprpaper.url = "github:hyprwm/hyprpaper";
        hyprlock.url = "github:hyprwm/hyprlock";
        waybar.url = "github:Alexays/Waybar";

        quickshell = {
            url = "github:quickshell-mirror/quickshell";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        wezterm.url = "github:wez/wezterm?dir=nix";
        ghostty.url = "github:ghostty-org/ghostty";

        neovim.url = "github:nix-community/neovim-nightly-overlay";
        helix.url = "github:helix-editor/helix";

        nix-index-database = {
            url = "github:nix-community/nix-index-database";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        nur.url = "github:nix-community/NUR";

        private_secrets = {
            url = "git+ssh://git@github.com/akshettrj/nixos_flake_secrets.git";
            inputs.nixpkgs.follows = "nixpkgs";
            inputs.flake-parts.follows = "flake-parts";
        };

        watgbridge.url = "github:akshettrj/watgbridge";
        # No nixpkgs follows: its packages then match what its CI pushes to the
        # wuphf Cachix cache, so hosts download them instead of building.
        wuphf.url = "github:wuphf-rs/wuphf-ai";

        odesli = {
            url = "github:Propheci/odesli-rs?dir=nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        merge_game = {
            url = "github:Propheci/merge_game";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        nixur.url = "github:Propheci/NixUR";

        rubikoid_base = {
            url = "github:Rubikoid/nix-base";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        awcc = {
            url = "github:akshettrj/AWCC";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        mcp_python = {
            url = "github:akshettrj/personal-mcp-py";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        caveman_skill = {
            url = "github:JuliusBrussee/caveman";
            flake = false;
        };

        improve_skill = {
            url = "github:shadcn/improve";
            flake = false;
        };

        # Pinned to a vetted commit; bump the rev deliberately after re-reviewing.
        i_have_adhd_skill = {
            url = "github:ayghri/i-have-adhd/f3e783bae5f4820416492091b3abeb670616c23a";
            flake = false;
        };

        # Pinned to a vetted commit; bump the rev deliberately after re-reviewing.
        # Only skills/ is used; the repo's hooks/band plugin code is not installed.
        ponytail_skill = {
            url = "github:DietrichGebert/ponytail/c01848810e995f356b91dfcf5d1d24fa8c5dda67";
            flake = false;
        };

        # Pinned to a vetted commit; bump the rev deliberately after re-reviewing.
        # aspects/ai/skills.nix installs every skill its plugin.json publishes.
        mattpocock_skills = {
            url = "github:mattpocock/skills/688f28b1fffc493a91d0d92f4a41ec1a8a853194";
            flake = false;
        };

        llm-agents.url = "github:numtide/llm-agents.nix";

        # Rust re-implementation of the Nix client, behind the deploy commands'
        # `--iets` flag (aspects/shell/home/deploy). Pinned to a release while
        # the project is young; nixpkgs is not followed so cache.numtide.com hits.
        iets.url = "github:numtide/iets/v0.3.0";

        # reVC (re Vice City) engine source. Not a flake and no longer packaged
        # in nixpkgs, so it is pinned here as a plain source tree and built by
        # the local overlay (see parts/overlays.nix + aspects/revc/package.nix).
        revc_src = {
            # Fetched over git with submodules so the vendored librw renderer
            # (a submodule) is populated; GitHub archive tarballs omit it.
            url = "git+https://github.com/mrxenginner/reVC.git?ref=miami&submodules=1";
            flake = false;
        };
    };

    outputs =
        inputs@{ flake-parts, ... }:
        flake-parts.lib.mkFlake { inherit inputs; } {
            imports = [
                ./parts/hosts.nix
                ./parts/configurations.nix
                ./parts/formatter.nix
                ./parts/overlays.nix
                ./parts/pkgs.nix
                ./parts/systems.nix
                ./parts/templates.nix
            ];

            perSystem = { pkgs, ... }: { packages.default = pkgs.hello; };
        };
}
