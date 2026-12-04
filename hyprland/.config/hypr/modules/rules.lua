-- rules.lua

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    -- Cider lives on its own scratchpad workspace, toggled with ALT + M
    name  = "cider-music-scratchpad",
    match = { class = "^(cider)$" },

    workspace = "special:music silent",
})

hl.window_rule({
    -- Discord lives on its own scratchpad workspace, toggled with ALT + D
    name  = "discord-chat-scratchpad",
    match = { class = "^([Dd]iscord)$" },

    workspace = "special:chat silent",
})
