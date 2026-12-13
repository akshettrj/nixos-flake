{
    config,
    inputs,
    pkgs,
    ...
}:
let
    user = {
        username = "akshettrj";
        homedir = "/home/akshettrj";
    };
in
{
    biryani = rec {
        platform.oracle_cloud = {
            enable = true;
            iscsi.enable = true;
        };
        system = {
            hostname = "oracleamperehyd";
            time_zone = "Asia/Kolkata";
            swap_devices = [ ];
        };
        primary_user = user.username;
        users.${user.username} = { inherit (user) homedir; };
        security = {
            sudo_without_password = true;
            polkit.enable = true;
        };

        hardware = {
            bluetooth.enable = false;
            nvidia.enable = false;
            pulseaudio.enable = false;
            graphics.enable = false;
            iphone.enable = false;
            logitech.enable = false;
        };

        # Various Services
        services = {
            virtualisation.enable = false;
            printing.enable = false;
            firewall = {
                enable = true;
                tcp_ports = [
                    22
                    80
                    443
                ];
                udp_ports = [ ];
            };
            pipewire.enable = false;
            openssh = {
                server = {
                    enable = true;
                    ports = [ 22 ];
                    password_authentication = false;
                    root_login = "no";
                    x11_forwarding = false;
                };
            };
            openvpn = {
                enable = true;
                allow_duplicate_cns = true;
                protocol = "udp";
                port = 1194;
                server_name = "server";
                dns = "cloudflare";
                enable_unbound = false;
                clients = [
                    "akshett"
                    "atlas"
                ];
                ca_dir = "/var/lib/openvpn";
                network = "10.8.0.0/24";
                cipher = "AES-256-GCM";
            };
            tailscale = {
                enable = true;
                advertise_exit_node = true;
            };
            xdg_portal.enable = false;
            telegram_bot_api = {
                enable = true;
                port = 8082;
                data_dir = config.biryani.user.homedir + "/.local/share/telegram-bot-api";
            };
            backups = {
                enable = true;
                client = {
                    enable = true;
                    # Must match raspi's backups.receiver.storagePath.
                    repositoryPath = "/mnt/hdd/restic";
                    jobs.self-hosted.paths = [
                        "/var/lib/firefly-iii"
                        "/var/lib/freshrss"
                        "/var/lib/vikunja/vikunja.db"
                        "/var/lib/navidrome"
                        "/var/lib/audiobookshelf"
                        "/var/lib/postgresql"
                    ];
                };
            };
            sync = {
                enable = true;
                group = "navidrome";
                devices = {
                    raspi.id = "NJURPXN-EV5J6RQ-CAKG53B-7GETTR3-UFGJBEQ-2GSYGIF-P27KQ46-EHNFKQQ";
                    alienrj.id = "EAGTE5Z-U4T2GZM-HAS3FYD-EEEC7LX-YKGPQ6M-ZAQ2ZPH-3LAOQRZ-YJS4XA5";
                    mac.id = "KSQEHMB-Q4EM5R4-WTICYHC-Y57QPAU-ZPDEVUJ-PCDNEWG-HUBFQBF-KYVJLQI";
                };
                folders.music = {
                    path = "/media/music";
                    permissions = {
                        owner = "akshettrj";
                        group = "navidrome";
                        mode = "0770";
                    };
                    devices = [
                        "raspi"
                        "alienrj"
                        "mac"
                    ];
                };
            };
            nginx.enable = true;
            self_hosted = {
                beach_bar_merge = {
                    enable = false;
                    port = 4535;
                    nginx = {
                        enable = true;
                        hostname = "merge.nfak.xyz";
                        enable_ssl = true;
                    };
                };
                firefly_iii = {
                    enable = false;
                    hostname = "ff.nfak.xyz";
                    nginx.enable_ssl = true;
                };
                nextcloud.reverse_proxy = {
                    enable = true;
                    hostname = "nc.nfak.xyz";
                    upstream_host = "raspi";
                    enable_ssl = true;
                };
                jellyfin.reverse_proxy = {
                    enable = true;
                    hostname = "jf.nfak.xyz";
                    upstream_host = "raspi";
                    enable_ssl = true;
                };
                postgresql = {
                    enable = true;
                    allowedLocalUsers = [ user.username ];
                    databases = [ user.username ];
                    ensureUsers = [
                        {
                            name = user.username;
                            ensureDBOwnership = true;
                        }
                    ];
                };
                dokuwiki = {
                    enable = false;
                    disable_registration = true;
                    hostname = "wiki.nfak.xyz";
                    nginx.enable_ssl = true;
                };
                vikunja = {
                    enable = true;
                    settings = {
                        service = {
                            enableregistration = false;
                            enableemailreminders = false;
                            customlogourl = "https://avatars.githubusercontent.com/u/176999088?v=4";
                        };
                        mailer = {
                            enabled = true;
                            forcessl = true;
                        };
                    };
                };
                watgbridge = {
                    enable = true;
                    settings = [
                        {
                            enabled = true;
                            instance_name = "jio";
                            config_file = null;
                            user = user.username;
                            group = "users";
                            max_runtime = "1d";
                            working_directory = user.homedir + "/work/watgbridge/jio";
                            after = [ "tgbotapi.service" ];
                            requires = [ "tgbotapi.service" ];
                        }
                        {
                            enabled = true;
                            instance_name = "vi";
                            config_file = null;
                            user = user.username;
                            group = "users";
                            max_runtime = "1d";
                            working_directory = user.homedir + "/work/watgbridge/vi";
                            after = [ "tgbotapi.service" ];
                            requires = [ "tgbotapi.service" ];
                        }
                    ];
                };
                # Its connectors, settings and chat ids live in private_secrets
                # (hosts/oracleamperehyd/wuphf.nix); tokens in /etc/secrets/wuphf-*.env.
                wuphf.enable = true;
                glance = {
                    enable = true;
                    port = 4534;
                    hostname = "glance.nfak.xyz";
                    pages = [
                        {
                            name = "HOME";
                            columns = [
                                {
                                    size = "small";
                                    widgets = [
                                        {
                                            type = "monitor";
                                            cache = "1h";
                                            title = "Self Hosted";
                                            sites = [
                                                {
                                                    title = "Navidrome";
                                                    url = "https://navi.nfak.xyz";
                                                    icon = "di:navidrome";
                                                }
                                                {
                                                    title = "Vikunja";
                                                    url = "https://vikunja.nfak.xyz";
                                                    icon = "di:vikunja";
                                                }
                                                {
                                                    title = "Firefly III";
                                                    url = "https://ff.nfak.xyz";
                                                    icon = "di:firefly-iii";
                                                }
                                                {
                                                    title = "FreshRSS";
                                                    url = "https://rss.nfak.xyz";
                                                    icon = "di:freshrss";
                                                }
                                                {
                                                    title = "Wallabag";
                                                    url = "https://read.cyks.in";
                                                    icon = "di:wallabag";
                                                }
                                                {
                                                    title = "AdGuard";
                                                    url = "https://dns.nfak.xyz";
                                                    icon = "di:adguard-home";
                                                }
                                            ];
                                        }
                                        {
                                            type = "server-stats";
                                            servers = [
                                                {
                                                    type = "local";
                                                    name = "Oracle Ampere Hyd";
                                                }
                                            ];
                                        }
                                        {
                                            type = "releases";
                                            cache = "1d";
                                            repositories = [ "glanceapp/glance" ];
                                        }
                                    ];
                                }
                                {
                                    size = "full";
                                    widgets = [
                                        {
                                            type = "split-column";
                                            widgets = [
                                                {
                                                    type = "weather";
                                                    units = "metric";
                                                    hour-format = "12h";
                                                    location = "Gurugram";
                                                }
                                                {
                                                    type = "weather";
                                                    units = "metric";
                                                    hour-format = "12h";
                                                    location = "Panchkula";
                                                }
                                            ];
                                        }
                                    ];
                                }
                            ];
                        }
                    ];
                };
            };
        };

        # Nix/NixOS specific
        nix = {
            garbage_collection.enable = false;
            nix_community_cache = true;
            hyprland_cache = false;
            helix_cache = true;
            wezterm_cache = false;
            numtide_cache = false;
        };

        # Appearance
        theming.enable = false;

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
            cachix.enable = false;
        };

        programs = {
            ai = {
                enable = true;
                mcpServers = { };
                skills = import ../../aspects/ai/skills.nix { inherit inputs; };
                herdr.enable = true;
                claude-code = {
                    enable = true;
                    mcpServers = null;
                };
            };
            media = {
                enable = false;
            };
            torrent = {
                enable = true;
                tremc.enable = true;
            };
            gaming = {
                enable = false;
            };
            editors = {
                main = "neovim";
                backup = "helix";
                neovim = {
                    enable = true;
                    nightly = false;
                };
                helix = {
                    enable = true;
                    nightly = false;
                };
                zeditor.enable = false;
                emacs.enable = false;
            };
            terminals.enable = false;
            browsers.enable = false;
            file_explorers = {
                main = "lf";
                backup = "yazi";
                lf.enable = true;
                yazi.enable = true;
            };
            extra_utilities = {
                taggie.enable = false;
            };
            launchers.enable = false;
            screenshot_tools.enable = false;
            notification_daemons.enable = false;
            clipboard_managers.enable = false;
            bars.enable = false;
            screenlocks.enable = false;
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

        desktop_environments.enable = false;
    };
}
