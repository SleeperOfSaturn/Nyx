{ pkgs, ... }:

{
  dconf.settings = {
    "org/gnome/system/proxy" = {
      mode = "none";
    };

    "org/gnome/system/proxy/socks" = {
      host = "127.0.0.1";
      port = 9050;
    };
  };
}
