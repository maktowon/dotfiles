{ pkgs, user, ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  hardware.graphics.enable = true;

  # Wayland screenshare and file pickers for GTK apps.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # wpctl (bound to the volume keys in hyprland/modules/keybinds.lua) and the
  # Pipewire node list the Quickshell volume/mic modules read.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # hyprland/modules/programs.lua opens Thunar with ALT+E.
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-volman
      thunar-archive-plugin
    ];
  };
  services.gvfs.enable = true; # trash, mounting removable drives
  services.tumbler.enable = true; # thumbnails

  # gsettings, which autostart.lua uses to point GTK apps at the Nordic theme.
  programs.dconf.enable = true;

  programs.firefox = {
    enable = true;
    # PWAsForFirefox: lets the extension install sites as standalone app windows
    nativeMessagingHosts.packages = [ pkgs.firefoxpwa ];
  };

  # The stowed .zshrc runs compinit; don't pay for it twice.
  programs.zsh.enableGlobalCompInit = false;

  # Replaces getty/override.conf + getty/install.sh from the stow tree.
  # tty1 only, not every console as services.getty.autologinUser would do.
  systemd.services."getty@tty1" = {
    overrideStrategy = "asDropin";
    serviceConfig.ExecStart = [
      "" # clear the unit's own ExecStart before adding ours
      "-${pkgs.util-linux}/sbin/agetty --autologin ${user} --noclear %I $TERM"
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-color-emoji
  ];
}
