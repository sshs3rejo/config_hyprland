-- User configuration overrides
-- Loaded after ~/.config/hypr/hyprland/keybinds.lua

hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

hl.bind("SUPER + escape", hl.dsp.global("quickshell:settingsToggle"), {description = "Toggle settings"})

hl.bind("SUPER + ALT + P", hl.dsp.global("quickshell:displayModesToggle"), {description = "Toggle display modes popup (Win+P)"})

-- Inicia/para a gravação do pitch (câmera do celular)
hl.bind("SUPER + U", hl.dsp.exec_cmd(HOME .. "/.local/bin/pitch-rec"), {description = "Gravar pitch"})
