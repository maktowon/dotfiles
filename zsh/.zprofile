# Start Hyprland on tty1 (autologin via getty); Quickshell locks the session.
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec start-hyprland
fi
