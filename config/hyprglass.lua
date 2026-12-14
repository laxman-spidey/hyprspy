
local noctalia = require("noctalia")

-- User-writable plugin build (hyprpm cannot write to /var/cache/hyprpm without sudo).
-- Rebuild with: hyprpm update, then copy the built .so here.
hl.plugin.load("/home/batman/.local/share/hyprpm/HyprGlass/hyprglass.so")

if not hl.plugin.hyprglass then
    print("[hyprland] hyprglass: plugin failed to load, glass disabled")
    return
end

local hg = hl.plugin.hyprglass

local FALLBACK_TINT = "ffffff18"

local function tint(alpha)
    local s = noctalia.colors and noctalia.colors.glass_tint
    s = (type(s) == "string") and (s:gsub("^0[xX]", "")) or FALLBACK_TINT
    if #s ~= 8 then s = FALLBACK_TINT end
    if alpha then s = s:sub(1, 6) .. string.format("%02x", alpha) end
    return tonumber(s, 16)
end

hg.config({
    default_theme  = "dark",   -- matches [theme] mode in ~/.config/noctalia
    default_preset = "apple",  -- windows
    brightness     = 1.0,
    dark           = { brightness = 1.0 },
    light          = { adaptive_boost = 0.5 },
    layers = {
        enabled           = true,
        mask_threshold    = 0.15,  -- keep above shadow opacity to avoid halos
        mask_feather      = 0.2,   -- smooth antialiased rounded corners
        -- live_resample_fps = 30,
    },
})

hg.preset("apple", {
    inherits             = "glass",

    -- edge_height          = 64,    -- rim bend steepness (20-40)
    edge_thickness_px    = 8,    -- rim width in px (16-24)
    fresnel_reflection   = 0.9,
    chromatic_aberration = 0.0,

    blur_strength        = 0.2,   -- low, heavy blur hides the lens
    blur_iterations      = 2,
    lens_distortion      = 0.2,
    noise_strength       = 0.0,

    fresnel_strength     = 0.5,
    specular_strength    = 0.8,
    specular_angle       = 330,
    bevel_strength       = 0.6,
    bevel_size           = 2.0,
    bevel_angle          = 315,
    bevel_shadow         = 0.35,
    bevel_tint           = 0.35,

    dark  = { brightness = 0.99, saturation = 1.5, vibrancy = 0.5,
              tint_color = 0xffffff05, adaptive_dim = 0.4 },
    light = { brightness = 1.05, saturation = 1.05,
              tint_color = 0xffffff18, adaptive_boost = 0.2 },
})

-- Cards/panels: Apple Liquid Glass.
-- edge_height = 0 keeps the wide refraction band alive: with a lens edge the
-- plugin ignores refraction_flow/refraction_spread and the glass reads flat.
-- The rim itself comes from the lit bevel (white, dark on the far side), the
-- fresnel edge glow and the specular highlight, all of which show on any
-- background instead of only refracting what is behind the panel.
hg.preset("panels", {
    inherits             = "apple",
    edge_thickness_px    = 20,
    edge_height          = 0,
    refraction_strength  = 2.0,
    refraction_flow      = 1.0,
    refraction_spread    = 1.0,
    lens_distortion      = 0.2,
    chromatic_aberration = 0.06,
    blur_strength        = 0.2,
    blur_iterations      = 3,

    fresnel_strength     = 1.0,
    fresnel_tint         = 0.0,
    fresnel_color        = 0xffffff00,
    specular_strength    = 1.0,
    specular_angle       = 315,

    bevel_strength       = 1.0,
    bevel_size           = 2.0,
    bevel_tint           = 0.1,
    bevel_shadow         = 0.55,
    bevel_angle          = 315,
    bevel_color          = 0xffffff00,

    dark  = { adaptive_dim = 0.0, brightness = 1.30, saturation = 1.35, tint_color = 0xffffff12 },
    light = { adaptive_boost = 0.0 },
})

-- 32 px bar: same rim, narrower band so the whole bar is not distorted
hg.preset("bar", {
    inherits             = "panels",
    edge_thickness_px    = 14,
    refraction_strength  = 1.5,
    lens_distortion      = 0.1,
    bevel_size           = 1.5,
    fresnel_strength     = 0.85,
})

hg.preset("pane", {
    inherits             = "panels",
})

hg.preset("widgets", {
    inherits             = "panels",
    bevel_size           = 2.0,
    blur_strength        = 0.2,
    blur_iterations      = 2,
    edge_thickness_px    = 12,
    edge_height          = 0,
})
hg.layer("noctalia-bar-default",     { preset = "bar", mask_mode = "contour" })
hg.layer("noctalia-dock",            { preset = "panels", mask_mode = "contour" })
hg.layer("noctalia-panel",           { preset = "panels", mask_mode = "contour", mask_feather = 0.0 })
hg.layer("noctalia-launcher",           { preset = "panels", mask_mode = "contour", mask_feather = 0.0 })
hg.layer("noctalia-attached-panel",  { preset = "panels", mask_mode = "contour", mask_feather = 0.0 })

hg.layer("noctalia-notification",    { preset = "pane", mask_feather = 0.2 })
hg.layer("noctalia-osd",             { preset = "widgets", })
hg.layer("noctalia-window-switcher", { preset = "pane", })

hg.layer("noctalia-desktop-.*",       { preset = "glass", mask_mode = "alpha" })
hg.layer("noctalia-desktop-widget-sysmon-0000000000000002",       { preset = "widgets"})
hg.layer("noctalia-desktop-widget-volume-0000000000000003",       { preset = "widgets"})
hg.layer("noctalia-desktop-widget-media_player-0000000000000004",       { preset = "widgets"})
hg.layer("noctalia-desktop-widget-sysmon-0000000000000005",       { preset = "widgets"})


hl.window_rule({ match = { class = "mpv" },     tag = "+hyprglass_disabled" })
hl.window_rule({ match = { fullscreen = true }, tag = "+hyprglass_disabled" })
