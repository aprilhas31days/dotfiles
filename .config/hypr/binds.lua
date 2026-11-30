local mod = "SUPER"

hl.bind(mod .. " + Return",          hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + Q",               hl.dsp.window.close())
hl.bind(mod .. " + F",               hl.dsp.window.fullscreen())
hl.bind(mod .. " + space",           hl.dsp.exec_cmd("qs ipc call Launcher toggle"))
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
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+ && qs ipc call OSD showBrightness $(brightnessctl get) &"), { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%- && qs ipc call OSD showBrightness $(brightnessctl get) &"), { locked = true })

-- Screenshots
hl.bind("Print",           hl.dsp.exec_cmd("grimblast copysave screen ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"))
hl.bind(mod .. " + Print", hl.dsp.exec_cmd("grimblast copysave area ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"))

hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))



-- App launchers
hl.bind(mod .. " + I", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "jetbrains-idea"       "idea"'))
hl.bind(mod .. " + A", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "jetbrains-studio"     "android-studio"'))
hl.bind(mod .. " + P", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "jetbrains-pycharm-ce" "pycharm"'))
hl.bind(mod .. " + B", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "firefox"              "firefox"'))
hl.bind(mod .. " + Y", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "YouTube Music for Desktop" "youtube-music-for-desktop"'))
hl.bind(mod .. " + V", hl.dsp.exec_cmd('~/.config/hypr/scripts/focus-or-launch.sh "code"                 "code"'))
