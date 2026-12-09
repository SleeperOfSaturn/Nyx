
{ config, pkgs, ... }:

{
  home.stateVersion = "26.05";

  imports = [
    ./nixcord.nix
    ./firefox.nix
    ./lazyvim.nix
    ./ghostty.nix
    ./tor-proxy.nix
  ];

  xdg.userDirs = {
    enable = true;
    createDirectories = true;

    desktop = "${config.home.homeDirectory}/Desktop";
    download = "${config.home.homeDirectory}/Downloads";
    templates = "${config.home.homeDirectory}/Templates";
    publicShare = "${config.home.homeDirectory}/Public";
    documents = "${config.home.homeDirectory}/Documents";
    music = "${config.home.homeDirectory}/Music";
    pictures = "${config.home.homeDirectory}/Pictures";
    videos = "${config.home.homeDirectory}/Videos";
  };
}

