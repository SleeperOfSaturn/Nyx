{ pkgs, ... }:

{
  # Enable X11.
  services.xserver.enable = true;

  # LightDM with the Pantheon greeter.
  services.xserver.displayManager.lightdm = {
    enable = true;

    greeters = {
      pantheon.enable = true;
      gtk.enable = false;
    };
  };

  # Pantheon desktop.
  services.desktopManager.pantheon = {
    enable = true;

    extraWingpanelIndicators = with pkgs; [
      wingpanel-indicator-namarupa
    ];

    extraSwitchboardPlugs = with pkgs; [
      switchboard-plug-useraccounts
    ];
  };

  # X11 keyboard layout.
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
}

