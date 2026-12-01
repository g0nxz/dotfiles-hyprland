-- Configuración de Hyprland (Lua - Hyprland 0.57+)
-- Migrada desde hyprland.conf + estetica.conf manteniendo pywal dinámico

local HOME = os.getenv("HOME") or "/home/g0nxz"

-----------------------------
---- COLORES PYWAL (WAL) ----
-----------------------------

local function load_wal_colors()
    local colors = {
        wal0  = "rgb(1a1b26)",
        wal4  = "rgb(7aa2f7)",
        wal5  = "rgb(bb9af7)",
        wal6  = "rgb(7dcfff)",
        wal5a = "rgba(bb9af7aa)",
    }

    local f = io.open(HOME .. "/.cache/wal/colors-hypr.conf", "r")
    if not f then
        return colors
    end

    for line in f:lines() do
        local key, val = line:match("^%s*%$(%w+)%s*=%s*(.-)%s*$")
        if key and val and val ~= "" then
            colors[key] = val
        end
    end
    f:close()
    return colors
end

local wal = load_wal_colors()


------------------
---- MONITORS ----
------------------

hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-1",     mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "",         mode = "preferred",    position = "auto",   scale = 1 })


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- NVIDIA (Wayland)
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GL_GSYNC_ALLOWED", "0")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    -- Cursor por software (NVIDIA)
    cursor = {
        no_hardware_cursors = 1,
    },

    input = {
        kb_layout = "es",
    },

    general = {
        gaps_in = 5,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border = { colors = { wal.wal4, wal.wal6 }, angle = 45 },
            inactive_border = wal.wal0,
        },
    },

    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 0.92,

        blur = {
            enabled = true,
            size = 3,
            passes = 2,
        },

        -- Estética: resplandor del color del tema (estetica.conf)
        shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = wal.wal5a,
            color_inactive = "rgba(00000055)",
        },
    },

    animations = {
        enabled = true,
    },
})


--------------------
---- ANIMATIONS ----
--------------------

hl.curve("wind",      { type = "bezier", points = { { 0.05, 0.9  }, { 0.1,  1.05  } } })
hl.curve("overshot",  { type = "bezier", points = { { 0.13, 0.99 }, { 0.29, 1.1   } } })
hl.curve("smoothOut", { type = "bezier", points = { { 0.36, 0    }, { 0.66, -0.56 } } })
hl.curve("liner",     { type = "bezier", points = { { 1,    1    }, { 1,    1     } } })

hl.animation({ leaf = "windows",       enabled = true, speed = 5,  bezier = "overshot",  style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 4,  bezier = "smoothOut", style = "slide" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4,  bezier = "wind",      style = "slide" })
hl.animation({ leaf = "border",        enabled = true, speed = 1,  bezier = "liner" })
hl.animation({ leaf = "borderangle",   enabled = true, speed = 80, bezier = "liner",     style = "loop" })
hl.animation({ leaf = "fade",          enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,  bezier = "overshot",  style = "slidevert" })

-- Animaciones de capas: rofi, menús y notificaciones con rebote (estetica.conf)
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,  bezier = "overshot",  style = "popin 85%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 3,  bezier = "smoothOut", style = "popin 85%" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 4,  bezier = "default" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3,  bezier = "default" })


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprlock")
    hl.exec_cmd("waybar")
    hl.exec_cmd("ghostty")
    hl.exec_cmd("dunst")
    hl.exec_cmd(HOME .. "/.config/hypr/wallpaper.sh")
    hl.exec_cmd("flameshot")
    hl.exec_cmd("sunshine")
end)


---------------------
---- KEYBINDINGS ----
---------------------

local mod = "SUPER"

hl.bind(mod .. " + Return", hl.dsp.exec_cmd("ghostty"))
hl.bind(mod .. " + Q",      hl.dsp.window.close())
hl.bind(mod .. " + space",  hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mod .. " + M",      hl.dsp.exit())

-- Cambiar y mover ventanas entre workspaces (1-5)
for i = 1, 5 do
    hl.bind(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end

-- Impr Pant → captura con flameshot
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"))

-- Wlogout
hl.bind(mod .. " + SHIFT + X", hl.dsp.exec_cmd("wlogout -b 5"))

-- Bloquear pantalla
hl.bind(mod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- Selector de wallpapers de Rofi
hl.bind(mod .. " + W", hl.dsp.exec_cmd(HOME .. "/.config/hypr/wallselect.sh"))

-- Volumen (teclas multimedia)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(HOME .. "/.local/bin/volumen up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(HOME .. "/.local/bin/volumen down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(HOME .. "/.local/bin/volumen mute"), { locked = true })


----------------------
---- WINDOW RULES ----
----------------------

hl.window_rule({ name = "float-nm",        match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ name = "float-blueman",   match = { class = "^(blueman-manager)$" },      float = true })
hl.window_rule({ name = "float-flameshot", match = { class = "^(flameshot)$" },            float = true })
hl.window_rule({ name = "float-open-file", match = { title = "^(Abrir archivo)$" },        float = true })
hl.window_rule({ name = "float-save-as",   match = { title = "^(Guardar como)$" },         float = true })

hl.window_rule({
    name   = "pavucontrol",
    match  = { class = "^(org.pulseaudio.pavucontrol)$" },
    float  = true,
    size   = { "monitor_w * 0.5", "monitor_h * 0.55" },
    center = true,
})


---------------------
---- LAYER RULES ----
---------------------

-- Animación de entrada de las notificaciones de dunst
hl.layer_rule({
    name      = "dunst-animation",
    match     = { namespace = "notifications" },
    animation = "popin 80%",
})

-- Desenfoque detrás de la barra, rofi y las notificaciones (estetica.conf)
hl.layer_rule({
    name         = "blur-ui-layers",
    match        = { namespace = "^(waybar|rofi|notifications)$" },
    blur         = true,
    ignore_alpha = 0.2,
})
