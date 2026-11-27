# Everything the dotfiles reach for. Grouped by the stow package that needs it,
# so a config and its dependency get added or dropped together.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # --- terminals (kitty is the one hyprland/modules/programs.lua opens) ---
    wezterm
    kitty
    ghostty

    # --- zsh/.zshrc ---
    oh-my-posh # prompt, config in omp/
    fzf # ctrl-t / alt-c / the `fp` picker
    eza # every ls alias
    bat # cat/catc/catp aliases and MANPAGER
    yazi # the `y` function, ctrl-o
    lazygit # the `lg` function, ctrl-g
    util-linux # `col`, used by MANPAGER
    less # the pager bat and git hand off to
    # zinit is not packaged here on purpose: .zshrc clones it into
    # ~/.local/share/zinit on first run and manages its plugins itself.

    # --- git/ ---
    git
    diff-so-fancy # [pager] diff and [interactive] diffFilter

    # yazi's search and preview helpers
    fd
    ripgrep
    file

    # --- nvim/ ---
    neovim

    # --- wezterm/sessions.sh ---
    gawk
    coreutils # base64, mktemp, date, dircolors

    # --- quickshell/ ---
    quickshell # the `qs` binary: bar, launcher, lock screen
    iproute2 # `ip` in bar/modules/Network.qml

    # --- hyprland/modules/keybinds.lua ---
    grim # screenshots
    slurp # region select for grim
    wl-clipboard # wl-copy
    playerctl # XF86Audio{Next,Prev,Play,Pause}
    hyprshutdown # ALT+SHIFT+Q (the bind falls back to hyprctl without it)

    # --- hyprland/modules/autostart.lua ---
    glib # gsettings
    gsettings-desktop-schemas # the org.gnome.desktop.interface keys it sets

    xdg-utils

    claude-code
  ];
}
