-- ╭──────────────────────────────────────────────────────────╮
-- │  Hyprland · Tokyo Night                                  │
-- │  Keybinds cheat sheet: SUPER + /                         │
-- ╰──────────────────────────────────────────────────────────╯

local c = require("colors")
-- helper scripts are installed as commands: sharkshell-lock, sharkshell-startup, sharkshell-keybinds

---- MONITOR -------------------------------------------------
-- Every screen at its highest refresh rate ("preferred" is often only 60 Hz).
-- Pin a specific one like this (see `hyprctl monitors`):
-- hl.monitor({ output = "DP-1", mode = "2560x1440@165", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })

---- PROGRAMS ------------------------------------------------
local terminal    = "kitty"
local fileManager = "nautilus"
local browser     = "gtk-launch \"$(xdg-settings get default-web-browser)\""   -- default browser
local menu        = "pkill -x rofi || rofi -show drun"

---- ENVIRONMENT ---------------------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- NVIDIA: only when the NVIDIA driver is loaded (these break video/OpenGL on AMD and Intel)
local nvidia = io.open("/proc/driver/nvidia/version", "r")
if nvidia then
    nvidia:close()
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NVD_BACKEND", "direct")
end
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")   -- Discord / VS Code native Wayland
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("MOZ_ENABLE_WAYLAND", "1")
-- Weather on the lock screen: "latitude,longitude,Place name" (remove the line to hide it)
hl.env("SHARKSHELL_WEATHER", "51.09,4.51,Duffel")
-- Wallpaper: put wallpaper.mp4 (live) and/or wallpaper.png (still, also used by the
-- lock screen) in ~/.local/share/sharkshell/, or point these at your own files:
-- hl.env("SHARKSHELL_WALLPAPER", "/path/to/video.mp4")
-- hl.env("SHARKSHELL_WALLPAPER_STILL", "/path/to/image.png")

---- AUTOSTART -----------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("qs -c sharkshell")        -- Quickshell: wallpaper, bar, dock, quick settings
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("sharkshell-startup")      -- shell + fastfetch + btop on workspace 1
end)

---- LOOK & FEEL ---------------------------------------------
-- Restrained: one accent, flat, subtle shadow. No glow, no gradients.
hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border   = "rgba(ffffff59)",
            inactive_border = "rgba(ffffff14)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding       = 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = false,
        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 4,
            color          = "rgba(00000066)",
            color_inactive = "rgba(00000033)",
        },
        blur = {
            enabled   = true,
            size      = 6,
            passes    = 2,
            noise     = 0.01,
            vibrancy  = 0.1,
            popups    = true,
            new_optimizations = true,
        },
    },
    animations = { enabled = true },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        vrr = 2,
        animate_manual_resizes = false,
        animate_mouse_windowdragging = false,
        -- apps open on the workspace you're on now. Otherwise everything launched from the
        -- dock (started on workspace 1 at login) jumped to workspace 1 the first time.
        initial_workspace_tracking = 0,
        allow_session_lock_restore = true,  -- if the lock screen crashes, a new one can take over (no red screen of death)
        on_focus_under_fullscreen = 1,   -- focusing a window behind a maximized one maximizes it instead
    },
    dwindle = { preserve_split = true },
    master  = { new_status = "master" },
    layers  = { allow_new_top_layers_over_existing_fullscreen = true },
    input = {
        kb_layout  = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = true },
    },
    cursor = { no_hardware_cursors = true },   -- avoids invisible/glitchy cursor on NVIDIA
})

---- ANIMATIONS (quick and calm) -----------------------------
hl.curve("out",    { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })   -- ease-out-expo-ish
hl.curve("linear", { type = "bezier", points = { {0, 0},    {1, 1} } })

hl.animation({ leaf = "windows",     enabled = true, speed = 3.5, bezier = "out" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3.5, bezier = "out", style = "popin 95%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "out", style = "popin 95%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "out" })
hl.animation({ leaf = "border",      enabled = true, speed = 3,   bezier = "out" })
hl.animation({ leaf = "borderangle", enabled = false })
hl.animation({ leaf = "fade",        enabled = true, speed = 3,   bezier = "out" })
hl.animation({ leaf = "layers",      enabled = true, speed = 3,   bezier = "out", style = "fade" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3.5, bezier = "out", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "out", style = "slidevert" })

---- BLUR FOR BAR / LAUNCHER / NOTIFICATIONS -----------------
for _, ns in ipairs({ "rofi", "swaync-control-center", "quickshell-dock", "quickshell-menu" }) do
    hl.layer_rule({ name = "blur-" .. ns, match = { namespace = ns }, blur = true, ignore_alpha = 0.3 })
end

---- WINDOW RULES --------------------------------------------
-- Apps open maximized (fill the screen, bar + dock stay visible).
-- Exceptions: terminals (kitty + the startup term-*), they tile side by side, and floating dialogs.
hl.window_rule({
    name  = "apps-maximized",
    match = { class = "negative:^(term-.*|kitty)$", float = false },
    fullscreen_state = "1 0",
})
hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({ name = "mixer-size", match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol)$" }, size = "860 560" })
for _, cls in ipairs({ "pavucontrol", "org.pulseaudio.pavucontrol", "nm-connection-editor", "nwg-look", "qt6ct", "swappy", "org.gnome.Calculator", "hyprland-run" }) do
    hl.window_rule({ name = "float-" .. cls, match = { class = "^(" .. cls .. ")$" }, float = true, center = true })
end
hl.window_rule({ name = "music-float", match = { class = "^(music-viz)$" }, float = true, size = "1100 380", center = true })
hl.window_rule({ name = "pip", match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true, size = "640 360", move = "monitor_w-660 monitor_h-380" })

---- KEYBINDS ------------------------------------------------
local mod = "SUPER"
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(mod .. " + Return",      exec(terminal))
hl.bind(mod .. " + Space",       exec(menu))
hl.bind(mod .. " + Super_L",     exec(menu), { release = true })   -- tap Super alone = app menu
hl.bind(mod .. " + B",           exec(browser))
hl.bind(mod .. " + E",           exec(fileManager))
hl.bind(mod .. " + Q",           hl.dsp.window.close())
hl.bind(mod .. " + F",           hl.dsp.window.fullscreen())
hl.bind(mod .. " + T",           hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P",           hl.dsp.window.pseudo())
hl.bind(mod .. " + J",           hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + L",           exec("loginctl lock-session"))
hl.bind(mod .. " + Escape",      exec("qs -c sharkshell ipc call menu expand power"))
hl.bind(mod .. " + N",           exec("swaync-client -t -sw"))
hl.bind(mod .. " + V",           exec("cliphist list | rofi -dmenu -p ' clipboard' | cliphist decode | wl-copy"))
hl.bind(mod .. " + M",           exec("kitty --class music-viz -o font_size=9 cava"))
hl.bind(mod .. " + SHIFT + C",   exec("hyprpicker -a"))
hl.bind(mod .. " + slash",       exec("sharkshell-keybinds"))
hl.bind(mod .. " + SHIFT + R",   hl.dsp.reload_config())
hl.bind(mod .. " + SHIFT + Escape", hl.dsp.exit())

-- screenshots
hl.bind("Print",                 exec("grim - | wl-copy && notify-send -i camera-photo 'Screenshot' 'Copied to clipboard'"))
hl.bind(mod .. " + SHIFT + S",   exec("grim -g \"$(slurp -b 1a1b26aa -c 7aa2f7ff -w 2)\" - | swappy -f -"))

-- focus (arrows + vim keys)
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down", k = "up" }) do
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ direction = dir }))
end

-- workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + Tab",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + S",           hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + CTRL + S",    hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mod .. " + mouse_down",  hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",    hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272",   hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273",   hl.dsp.window.resize(), { mouse = true })

-- media / volume
hl.bind("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",     exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind(mod .. " + period", exec("playerctl next"))
hl.bind(mod .. " + comma",  exec("playerctl previous"))
hl.bind(mod .. " + SHIFT + P", exec("playerctl play-pause"))

---- MINIMIZE ------------------------------------------------
-- Hyprland has no minimized state: a minimized window moves to a hidden
-- workspace and clicking the app in the dock brings it back.
-- Ways to minimize: SUPER + H, or click the focused app's dock icon.
-- (The "–" title-bar button can't work: Hyprland ignores that request.)
local function minimize(w)
    if not w then return end
    hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", window = "address:" .. w.address }))
    -- moving to a special workspace opens it; close it again so the window is really hidden
    local sp = hl.get_active_special_workspace()
    if sp and sp.name == "special:minimized" then
        hl.dispatch(hl.dsp.workspace.toggle_special("minimized"))
    end
end
hl.on("window.minimize", function(w, minimized) if minimized then minimize(w) end end)
hl.bind(mod .. " + H", function() minimize(hl.get_active_window()) end)

---- TERMINALS TILE ------------------------------------------
-- kitty shows its window a moment before it sets its class, so the
-- "apps-maximized" rule can catch it by mistake. Once the class is known,
-- un-maximize terminals so they tile next to the others.
local function tile_terminal(w)
    if not w or w.floating then return end
    local c = w.class or ""
    if (c == "kitty" or c:match("^term%-")) and (w.fullscreen or 0) == 1 then
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, window = "address:" .. w.address }))
    end
end
hl.on("window.class", tile_terminal)
hl.on("window.fullscreen", tile_terminal)   -- the maximize lands after the class is set
