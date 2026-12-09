#nixos/users/saturn.nix
{ pkgs, ... }:

{
  users.users.saturn = {
    isNormalUser = true;
    description = "saturn";
    shell = pkgs.fish;

    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "dialout"
      "audio"
      "input"
      "surface-control"
      "usbmux"
    ];
  };
  services.gnome.evolution-data-server.enable = true;
  services.gnome.gnome-online-accounts.enable = true;
  services.gnome.gnome-keyring.enable = true;

  programs.dconf.enable = true;
}
