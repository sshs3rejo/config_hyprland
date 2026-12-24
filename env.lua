-- User configuration overrides
-- Loaded after ~/.config/hypr/hyprland/env.lua

-- Force modern Intel VA-API driver (intel-media-driver) for UHD 620 / Kaby Lake-R
hl.env("LIBVA_DRIVER_NAME", "iHD")
