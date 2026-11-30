{ pkgs, ... }:

{
  services.printing.enable = true;
  services.tailscale.enable = true;
  services.openssh.enable = true;
  services.iptsd.enable = true;
  services.thermald.enable = true;
  services.howdy.enable = false;
  services.ollama.enable = true;
}
