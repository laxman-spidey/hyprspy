-- Monitor wiki https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Example: output can be found with hyprctl monitors. Edit variables.lua for the monitor outputs instead of here directly
-- hl.monitor({
--     output    = MONITOR1,
--     mode      = "1920x1080@60",
--     position  = "0x0",
--     scale     = "1",
-- })

hl.monitor({
    output    = MONITOR1,
    mode      = "preferred",
    position  = "auto",
    scale     = "auto",
    bitdepth  = 10, -- 10-bit for smoother gradients

    -- No cm = "hdr": the desktop stays normal SDR (correct brightness/colors).
    -- render:cm_auto_hdr is disabled (see config/misc.lua), so fullscreen
    -- games/apps also stay SDR; use the bar's HDR buttons to opt in explicitly.
})
