{ config, pkgs, ... }:

{
  nixpkgs.config.allowUnfreePredicate = _: true;

  home.username = "loafey";
  home.homeDirectory = "/Users/loafey";

  home.stateVersion = "26.05"; # Please read the comment before changing.

  home.packages = with pkgs; [
    delta
    lsd
    gnused
    lazygit
    alacritty
    tmux
    jujutsu
    wireguard-tools
    docker
    colima
    act
    tart
    ripgrep
    xmrig
  ];

  imports = [
    ./zsh
    ./grompt
    ./alacritty
    ./tmux
    ./code/mac.nix
    ./zed/mac.nix
    ./git
  ];

  home.file = { };

  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
