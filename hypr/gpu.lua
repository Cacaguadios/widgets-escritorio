-- Elige qué GPU dibuja el escritorio. Se decide al iniciar sesión:
--   con un monitor externo en la NVIDIA -> NVIDIA (evita copiar cada cuadro)
--   solo la pantalla de la laptop       -> Intel  (gasta menos batería)
-- Si un arranque con NVIDIA no termina, el siguiente usa Intel.
-- Para forzar Intel siempre: touch ~/.config/caelestia/forzar-intel
local home  = os.getenv("HOME")
local marca = home .. "/.local/state/caelestia/arranque-nvidia"

local function leer(ruta)
    local f = io.open(ruta)
    if not f then return nil end
    local t = f:read("*l")
    f:close()
    return t
end
local function existe(ruta)
    local f = io.open(ruta)
    if f then f:close() end
    return f ~= nil
end

-- En una recarga la variable ya está puesta y no hay nada que decidir
if os.getenv("AQ_DRM_DEVICES") then return end

local nvidia, intel, externo
for n = 0, 7 do -- el número de tarjeta puede cambiar entre arranques
    local base = "/sys/class/drm/card" .. n
    local marca_gpu = leer(base .. "/device/vendor")
    if marca_gpu == "0x8086" then
        intel = "/dev/dri/card" .. n
    elseif marca_gpu == "0x10de" then
        nvidia = "/dev/dri/card" .. n
        for _, salida in ipairs({ "HDMI-A-1", "HDMI-A-2", "DP-1", "DP-2", "DP-3", "DP-4" }) do
            if leer(base .. "/" .. base:match("card%d") .. "-" .. salida .. "/status") == "connected"
                or leer(base .. "-" .. salida .. "/status") == "connected" then
                externo = true
            end
        end
    end
end
if not (nvidia and intel) then return end

local fallo = existe(marca)
os.remove(marca)
if externo and not fallo and not existe(home .. "/.config/caelestia/forzar-intel") then
    local f = io.open(marca, "w")
    if f then f:close() end
    hl.on("hyprland.start", function() hl.exec_cmd("sleep 15; rm -f '" .. marca .. "'") end)
    hl.env("AQ_DRM_DEVICES", nvidia .. ":" .. intel)
else
    hl.env("AQ_DRM_DEVICES", intel .. ":" .. nvidia)
end
