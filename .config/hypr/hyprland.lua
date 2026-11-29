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
        border_size = 1,
        col = {
            active_border   = "rgba(c4687ccc)",
            inactive_border = "rgba(1a0f1e55)",
        },
        layout = "dwindle",
    },
})

-- ── Decoration ───────────────────────────────────────────
hl.config({
    decoration = {
        rounding = 12,

        active_opacity   = 0.92,
        inactive_opacity = 0.78,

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

-- ── Keybindings ──────────────────────────────────────────
local mod = "SUPER"

hl.bind(mod .. " + Return",          hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + Q",               hl.dsp.window.close())
hl.bind(mod .. " + F",               hl.dsp.window.fullscreen())
hl.bind(mod .. " + space",           hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mod .. " + SHIFT + space",   hl.dsp.exec_cmd("rofi -show window"))
hl.bind(mod .. " + E",               hl.dsp.exec_cmd("rofi -show emoji"))
hl.bind(mod .. " + SHIFT + L",       hl.dsp.exec_cmd("hyprlock"))

-- Workspaces
for i = 1, 5 do
    hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Focus
hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left"  }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up"    }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down"  }))

-- Move windows
hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left"  }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up"    }))
hl.bind(mod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down"  }))

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true })

-- Screenshots
hl.bind("Print",                  hl.dsp.exec_cmd("grimblast copy screen"))
hl.bind("SHIFT + Print",          hl.dsp.exec_cmd("grimblast copy area"))
hl.bind(mod .. " + Print",        hl.dsp.exec_cmd("grimblast copy active"))
hl.bind("CTRL + Print",           hl.dsp.exec_cmd("grimblast copysave screen ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"))
hl.bind("CTRL + SHIFT + Print",   hl.dsp.exec_cmd("grimblast copysave area ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"))

-- Resize submap
hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("right",  function() hl.window.resize({ x =  20, y =   0, relative = true }) end, { repeating = true })
    hl.bind("left",   function() hl.window.resize({ x = -20, y =   0, relative = true }) end, { repeating = true })
    hl.bind("up",     function() hl.window.resize({ x =   0, y = -20, relative = true }) end, { repeating = true })
    hl.bind("down",   function() hl.window.resize({ x =   0, y =  20, relative = true }) end, { repeating = true })
    hl.bind("escape", hl.dsp.submap("reset"))
end)

hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))

-- App launchers
hl.bind(mod .. " + I", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "jetbrains-idea"       "idea"'))
hl.bind(mod .. " + A", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "jetbrains-studio"     "android-studio"'))
hl.bind(mod .. " + P", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "jetbrains-pycharm-ce" "pycharm"'))
hl.bind(mod .. " + B", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "firefox"              "firefox"'))
hl.bind(mod .. " + Y", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "YouTube Music for Desktop" "youtube-music-for-desktop"'))
hl.bind(mod .. " + V", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "code"                 "code"'))

-- ── Autostart ────────────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("mpvpaper -o 'no-audio loop panscan=1.0' '*' ~/wallpapers/hypnotic-eyes-moewalls-com.mp4")
    hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("hypridle")
end)
