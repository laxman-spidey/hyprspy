-- hyprliquid: Liquid Glass / Acrylic / Mica / Aero materials.
-- Built from https://github.com/zaregototsukai/hyprliquid at the commit pinned
-- for Hyprland 0.57.2 (16abd07), installed in the user tree:
--     ~/.local/src/hyprliquid   (cmake --build build/Release)
-- To go back to HyprGlass, swap this require with config.hyprglass in hyprland.lua.

local PLUGIN = "/home/batman/.local/src/hyprliquid/build/Release/libhyprliquid.so"

hl.plugin.load(PLUGIN)

if not hl.plugin.hyprliquid then
    print("[hyprland] hyprliquid: plugin failed to load, materials disabled")
    return
end

-- Global defaults. A rule value wins over the matching global value.
hl.config({
    plugin = {
        hyprliquid = {
            enabled                   = true,

            -- Restart-only switches, keep them off unless a client needs them.
            watch_system_color_scheme = false,
            background_sharing        = false,

            corner_radius             = 16,
            glass_thickness           = 500.0,
            glass_ior                 = 1.035,
            glass_dispersion          = false,   -- RGB fringing along the rim
            highlight_style           = 4,       -- 3 = OS 26 style, 4 = OS 27 style
            brightness                = 1.0,     -- >1 washes the wallpaper into milk
            -- tint_color             = "rgba(0x00, 0x00, 0x00, 0.08)",  -- optional tint
        },
    },
})

-- Layer surfaces: one rule per Noctalia namespace.
-- effect = none | liquid_glass | acrylic | acrylic_thin | mica | mica_alt | aero
-- radius = corner radius of the drawn shape, vdf = VDF map mode
-- (0 single rounded rect, 1 several separated rects, 2 dense/packed rects).
local layers = {
    { "noctalia-bar-default",       12, 1, "liquid_glass" },
    { "noctalia-panel",             32, 0, "liquid_glass" },
    { "noctalia-attached-panel",    24, 0, "liquid_glass" },
    { "noctalia-dock",              24, 0, "liquid_glass" },
    { "noctalia-notification",      16, 0, "liquid_glass" },
    { "noctalia-osd",               16, 0, "liquid_glass" },
    { "noctalia-window-switcher",   16, 0, "liquid_glass" },
    { "noctalia-desktop-widget-.*", 16, 0, "liquid_glass" },
}

for _, layer in ipairs(layers) do
    hl.layer_rule({
        name    = "hyprliquid-" .. layer[1],
        match   = { namespace = layer[1] },

        ["hyprliquid:effect"]                = layer[4],
        ["hyprliquid:corner_radius"]         = layer[2],
        ["hyprliquid:vdf_map_mode"]          = layer[3],
        ["hyprliquid:vdf_map_update_policy"] = "onchange",
    })
end

-- Windows: liquid glass on the editor/browser, so the effect can be compared
-- against the layers above.
hl.window_rule({
    name    = "hyprliquid-editor",
    match   = { class = "^(ai\\.opencode\\.opencode|google-chrome)$" },
    rounding  = 24,
    border_size = 0,
    no_blur   = true,
    no_shadow = true,

    ["hyprliquid:rounding_lua"] = 24,
    ["hyprliquid:effect"]       = "liquid_glass",
})
