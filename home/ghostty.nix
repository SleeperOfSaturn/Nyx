{ config, pkgs, ... }:

{
  programs.ghostty = {
    enable = true;

    settings = {
      theme = "Gruvbox Dark Harder";

      window-decoration = "server";
      window-theme = "dark";
      gtk-titlebar = false;
    };
  };

  xdg.configFile."ghostty/themes/Gruvbox Dark Harder".source =
    ../nixos/assets/gruvbox-dark-harder/ghostty;
}
