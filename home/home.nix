
{ config, pkgs, ... }:

{
  home.stateVersion = "26.05";

  imports = [
    ./firefox.nix
    ./lazyvim.nix
    ./ghostty.nix
    ./nixcord.nix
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

  xdg.desktopEntries.vesktop = {
    name = "Vesktop";
    genericName = "Internet Messenger";
    exec = "vesktop %U";
    icon = "vesktop";
    terminal = false;

    categories = [
      "Network"
      "InstantMessaging"
      "Chat"
    ];

    mimeType = [
      "x-scheme-handler/discord"
    ];

    settings = {
      StartupWMClass = "Vesktop";
      X-GNOME-UsesNotifications = "true";
    };
  };
}

