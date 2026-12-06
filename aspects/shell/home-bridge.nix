{ biryani, ... }: {
    config.biryani.shells = {
        aliases = biryani.shells.aliases;
        bash.enable = biryani.shells.bash.enable;
        deploy.iets.enable = biryani.shells.deploy.iets.enable;
        eza.enable = biryani.shells.eza.enable;
        fish.enable = biryani.shells.fish.enable;
        fzf.enable = biryani.shells.fzf.enable;
        main = biryani.shells.main;
        nushell.enable = biryani.shells.nushell.enable;
        starship.enable = biryani.shells.starship.enable;
        zoxide.enable = biryani.shells.zoxide.enable;
        zsh.enable = biryani.shells.zsh.enable;
    };
}
