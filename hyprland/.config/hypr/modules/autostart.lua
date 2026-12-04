-- autostart.lua

local programs = require("modules.programs")

hl.on("hyprland.start", function ()
  hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme Nordic")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")

  hl.exec_cmd(programs.terminal)
  hl.exec_cmd(programs.desktopShell)
  hl.exec_cmd(programs.music)
  hl.exec_cmd(programs.discord)

  -- lock the screen on the startup
  hl.exec_cmd("sh -c 'for i in $(seq 100); do qs ipc call lock lock && break; sleep 0.1; done'")
end)
