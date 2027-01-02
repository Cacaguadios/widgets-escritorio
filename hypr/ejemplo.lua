-- Copia lo que quieras a ~/.config/caelestia/hypr-user.lua
require("gpu") -- con gpu.lua en ~/.config/caelestia/. Solo para portátiles Intel + NVIDIA

hl.curve("rebote", { type = "bezier", points = { { 0.2, 1.15 }, { 0.35, 1 } } })
hl.curve("suave", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "rebote", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "rebote" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "suave", style = "slidefade 25%" })

hl.on("hyprland.start", function() hl.exec_cmd("sleep 2; qs -p ~/.config/widgets-escritorio -n -d") end)
hl.bind("SUPER + J", hl.dsp.exec_cmd("qs -p ~/.config/widgets-escritorio ipc call widgets alternar"))
hl.bind("SUPER + SHIFT + J", hl.dsp.exec_cmd("qs -p ~/.config/widgets-escritorio ipc call widgets siguienteModo"))

-- Indicador del monitor activo: sin animación de entrada, para que el marco salga en su sitio
hl.layer_rule({ match = { namespace = "indicador-monitor" }, no_anim = true })
