let
    config_flake_path = "~/.config/nixos-flake";
in
{
    cp = "cp -rvi";
    rm = "rm -vi";
    rsync = "rsync -urvP";
    nh-boot = "nh os boot ${config_flake_path}";
    nh-build = "nh os build ${config_flake_path}";
    hm-news = "home-manager news --flake ${config_flake_path}";

    vimwiki = "nvim +'VimwikiUISelect'";
}
