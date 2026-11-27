# GTK theming
{ pkgs, ... }:

{
  gtk = {
    enable = true;

    theme = {
      name = "Nordic";
      package = pkgs.nordic;
    };
  };

  # Hyprland is not an XDG desktop, so nothing else sets this for us.
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
