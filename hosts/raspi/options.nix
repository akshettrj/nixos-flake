{ inputs, pkgs, ... }:
let
    user = {
        username = "akshettrj";
        homedir = "/home/akshettrj";
    };
in
{
    biryani = {
        system = {
            hostname = "raspi";
            time_zone = "Asia/Kolkata";
            swap_devices = [
                {
                    device = "/var/lib/swapfile";
                    size = 6 * 1024;
                }
            ];
        };
        primary_user = user.username;
        users.${user.username} = { inherit (user) homedir; };
        security = {
            sudo_without_password = true;
            polkit.enable = true;
        };

        hardware = {
            bluetooth.enable = true;
            pulseaudio.enable = false;
            nvidia.enable = false;
            graphics.enable = true;
            iphone.enable = false;
            logitech.enable = false;
        };

        # Various Services
        services = {
            virtualisation.enable = false;
            nginx.enable = false;
            printing.enable = false;
            firewall = {
                enable = true;
                tcp_ports = [ 22 ];
                udp_ports = [ ];
            };
            pipewire.enable = true;
            openssh = {
                server = {
                    enable = true;
                    ports = [ 22 ];
                    password_authentication = true;
                    root_login = "prohibit-password";
                    x11_forwarding = true;
                };
            };
            tailscale = {
                enable = true;
                advertise_exit_node = true;
            };
            xdg_portal.enable = false;
            telegram_bot_api.enable = false;
            self_hosted.nextcloud = {
                enable = true;
                hostname = "nc.nfak.xyz";
                # Bulk storage lives on the external HDD, alongside cmu_lectures.
                data_dir = "/mnt/hdd/nextcloud";
            };
            # Jellyfin's own state stays on the SD card; `media_dirs` (on the
            # external HDD) is set in the private_secrets raspi module.
            self_hosted.jellyfin.enable = true;
            # Only wuphf's Instagram connector, on a home IP, against the core on
            # oracleamperehyd over Tailscale (private_secrets hosts/raspi/wuphf.nix);
            # its tokens in /etc/secrets/wuphf-instagram-main.env.
            self_hosted.wuphf.enable = true;
            openvpn.enable = false;
            backups = {
                enable = true;
                receiver = {
                    enable = true;
                    # Keep incoming Restic repositories on the external HDD.
                    storagePath = "/mnt/hdd/restic";
                };
                # Back up raspi's own SD-card state (e.g. Jellyfin) to the HDD
                # receiver above; repositoryHost defaults to "raspi", so the jobs
                # write locally rather than over SFTP.
                client.enable = true;
            };
            sync = {
                enable = true;
                devices = {
                    oracleamperehyd.id = "MN7HKXB-MRNQOWO-WO3RFUU-5CLLC2S-SXZX464-3TUAHNU-DLH2PVJ-AYA4UAL";
                    alienrj.id = "EAGTE5Z-U4T2GZM-HAS3FYD-EEEC7LX-YKGPQ6M-ZAQ2ZPH-3LAOQRZ-YJS4XA5";
                };
                folders.music = {
                    path = "/home/akshettrj/media/music";
                    devices = [
                        "oracleamperehyd"
                        "alienrj"
                    ];
                };
            };
        };

        # Nix/NixOS specific
        nix = {
            garbage_collection.enable = true;
            nix_community_cache = true;
            hyprland_cache = true;
            helix_cache = true;
            wezterm_cache = false;
            numtide_cache = false;
        };

        # Appearance
        theming = {
            enable = false;
            fonts = {
                nerdfonts = [
                    "jetbrains-mono"
                    "iosevka"
                ];
                main = {
                    name = "Iosevka NF";
                    size = 13;
                };
                backups = [
                    {
                        name = "JetBrainsMono NF";
                        size = 13;
                    }
                ];
            };
            gtk = true;
            qt = true;
            cursor = {
                package = pkgs.whitesur-cursors;
                name = "WhiteSur-cursors";
                size = 26;
            };
            minimum_brightness = 40;
            wallpaper = "${inputs.wallpapers}/panda-2-1920×1080.png";
            matugen.enable = true;
        };

        dev = {
            git = {
                enable = true;
                user = {
                    name = "Akshett Rai Jindal";
                };
                delta.enable = true;
                default_branch = "main";
            };
            direnv.enable = true;
            cachix.enable = true;
        };

        programs = {
            media = {
                enable = false;
                services.mpris.enable = true;
                audio = {
                    mpd = {
                        enable = false;
                        ncmpcpp.enable = false;
                    };
                };
                video = {
                    mpv.enable = true;
                    vlc.enable = false;
                    stremio.enable = false;
                    jellyfin.enable = false;
                };
                picture = {
                    feh.enable = true;
                    sxiv.enable = true;
                };
                documents = {
                    zathura = {
                        enable = true;
                        useMupdf = true;
                    };
                    sioyek.enable = true;
                };
            };
            torrent = {
                enable = true;
                tremc.enable = true;
            };
            editors = {
                main = "neovim";
                backup = "helix";
                neovim = {
                    enable = true;
                    nightly = true;
                };
                helix = {
                    enable = true;
                    nightly = false;
                };
                zeditor.enable = false;
                emacs.enable = false;
            };
            terminals = {
                enable = false;
                main = "wezterm";
                backup = "alacritty";
                wezterm = {
                    enable = true;
                    use_official_package = false;
                    font_size = 10;
                    enable_wayland = false;
                };
                alacritty = {
                    enable = true;
                    font_size = 11;
                };
                ghostty.enable = false;
            };
            browsers = {
                enable = false;
                main = "brave";
                brave = {
                    enable = true;
                    cmd_args = [ ];
                };
                firefox.enable = true;
                chromium.enable = false;
                chrome.enable = false;
            };
            file_explorers = {
                main = "lf";
                backup = "yazi";
                lf.enable = true;
                yazi.enable = true;
            };
            launchers = {
                enable = false;
                bemenu = {
                    enable = true;
                    font_size = 13;
                };
            };
            screenshot_tools = {
                enable = false;
                flameshot.enable = true;
                wayshot.enable = true;
                shotman.enable = true;
                hyprshot.enable = true;
            };
            screenlocks = {
                enable = false;
                swaylock.enable = true;
                hyprlock.enable = false;
            };
            clipboard_managers = {
                enable = false;
                copyq.enable = true;
            };
            notification_daemons = {
                enable = false;
                dunst = {
                    enable = true;
                    font_size = 10;
                };
            };
            bars = {
                enable = false;
                waybar = {
                    enable = true;
                    use_official_package = false;
                    heights = 28;
                    font_size = 12;
                    separator_size = 18;
                    icon_size = 15;
                    tray_spacing = 8;
                    is_laptop = true;
                    systemd_target = "hyprland-session.target";
                };
            };
            extra_utilities = {
                drivedlgo.enable = true;
                rclone.enable = true;
            };
        };

        shells = {
            main = "zsh";
            aliases = import ../../aspects/shell/aliases.nix;
            deploy.iets.enable = false;
            bash.enable = true;
            fish.enable = false;
            nushell.enable = false;
            zsh.enable = true;

            eza.enable = true;
            fzf.enable = true;
            starship.enable = true;
            zoxide.enable = true;
        };

        desktop_environments = {
            enable = false;
            defaults = {
                "/dev/tty1" = "hyprland";
            };
            wayland.enable = true;
            hyprland = {
                enable = true;
                use_official_packages = false;
                scroll_factor = 0.2;
                launcher = "bemenu";
                screenlock = "swaylock";
                screenshot_tool = "hyprshot";
                clipboard_manager = "copyq";
                monitors = [ ];
            };
        };
    };
}
