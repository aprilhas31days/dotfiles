-- ╔══════════════════════════════════════════════════════╗
-- ║           hyprland.lua — oshi no ko rice             ║
-- ║   palette: deep void · crimson · mauve · dusty rose  ║
-- ╚══════════════════════════════════════════════════════╝

-- ── NVIDIA env ───────────────────────────────────────────
hl.env("LIBVA_DRIVER_NAME",         "nvidia")
hl.env("XDG_SESSION_TYPE",          "wayland")
hl.env("GBM_BACKEND",               "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

-- ── Wayland app hints ─────────────────────────────────────
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM",              "wayland")
hl.env("_JAVA_AWT_WM_NONREPARENTING",  "1")

-- ── Monitor ──────────────────────────────────────────────
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- ── Input ────────────────────────────────────────────────
hl.config({
    cursor = {
        no_hardware_cursors = true,
    },
    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        touchpad = {
            natural_scroll = true,
        },
    },
})

-- ── General ──────────────────────────────────────────────
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 12,
        border_size = 2,
        col = {
            active_border   = "rgba(d6486ae6)",
            inactive_border = "rgba(2a1f30ff)",
        },
        layout = "dwindle",
    },
})

-- ── Decoration ───────────────────────────────────────────
hl.config({
    decoration = {
        rounding = 12,

        active_opacity   = 0.9,
        inactive_opacity = 0.9,
        dim_inactive     = true,
        dim_strength     = 0.1,

        blur = {
            enabled    = true,
            size       = 8,
            passes     = 3,
            xray       = false,
            noise      = 0.02,
            contrast   = 0.9,
            brightness = 0.85,
        },

        shadow = {
            enabled        = true,
            range          = 20,
            render_power   = 3,
            color          = "rgba(0a0610cc)",
            color_inactive = "rgba(0a061066)",
        },
    },
})

-- ── Animations ───────────────────────────────────────────
hl.config({ animations = { enabled = true } })

hl.curve("quint",  { type = "bezier", points = { {0.05, 0.9},  {0.1,  1.05} } })
hl.curve("smooth", { type = "bezier", points = { {0.0,  0.0},  {0.2,  1.0}  } })
hl.curve("drift",  { type = "bezier", points = { {0.25, 0.46}, {0.45, 0.94} } })

hl.animation({ leaf = "windows",     enabled = true, speed = 5,  bezier = "quint",  style = "slide"      })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 5,  bezier = "quint",  style = "slide"      })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 4,  bezier = "smooth", style = "popin 80%"  })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4,  bezier = "drift"                        })
hl.animation({ leaf = "fade",        enabled = true, speed = 4,  bezier = "smooth"                       })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5,  bezier = "quint",  style = "slidevert"  })
hl.animation({ leaf = "border",      enabled = true, speed = 8,  bezier = "smooth"                       })

-- ── Layouts ──────────────────────────────────────────────
hl.config({
    dwindle = {
        preserve_split = true,
    },
})

-- ── Misc ─────────────────────────────────────────────────
hl.config({
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        animate_manual_resizes  = true,
        mouse_move_enables_dpms = true,
    },
})

-- ── Window rules ─────────────────────────────────────────
hl.windowrulev2("opacity 1.0 override 1.0 override", "class:^(kitty)$")

-- ── Keybindings ──────────────────────────────────────────
dofile(os.getenv("HOME") .. "/.config/hypr/binds.lua")

-- ── Autostart ────────────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh")
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("eww daemon")
end)
