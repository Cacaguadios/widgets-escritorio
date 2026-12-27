# widgets-escritorio

Widgets para Hyprland + [Caelestia](https://github.com/caelestia-dots/shell), hechos con Quickshell.
Corren aparte de Caelestia, así que sus actualizaciones no los rompen, y toman los colores del tema activo.

![Mascotas de Claude, Codex y Antigravity](docs/mascotas.gif)

## Qué incluye

- **Mascotas**: aparece una por cada IA que está trabajando. Sola, pasea; con dos o tres, juegan a la pelota.
  Avisan con "¡te toca!" si la IA espera tu respuesta y celebran al terminar.
- **Sensores** (monitor principal): temperatura y uso de CPU y GPU, RPM de los ventiladores, RAM, red y disco.
  Al traerlo al frente muestra también los programas que más CPU usan.
- **Franja** (monitor vertical): música con controles y estado de cada IA. Reserva su espacio, así las
  ventanas nunca la tapan.
- **Calendario** (pantalla del portátil).
- **Fondos**: uno distinto por monitor.
- **Modos**: al cambiar el perfil de energía se activan o quitan los efectos del escritorio.

## Requisitos

Hyprland con Caelestia, `quickshell`, `python`, `power-profiles-daemon` y JetBrainsMono Nerd Font.
Opcionales: `nvidia-smi` y [herdr](https://herdr.dev), que da el estado exacto de Claude y Codex.

## Instalación

```bash
git clone https://github.com/Cacaguadios/widgets-escritorio.git ~/.config/widgets-escritorio
qs -p ~/.config/widgets-escritorio
```

1. En `Comun.qml`, pon los nombres de tus monitores (`hyprctl monitors`) y las rutas de tus fondos.
   Los fondos no se incluyen.
2. Para que los fondos se vean, desactiva el de Caelestia en `~/.config/caelestia/shell.json`:
   `{"background": {"wallpaperEnabled": false}}`
3. Copia de `hypr/ejemplo.lua` el arranque automático y los atajos.

### Ventiladores

`instalar-ventiladores.sh` lee los RPM del controlador embebido en **placas Clevo**
(probado solo en una Gigabyte G5 KF5). Es de solo lectura, y si la prueba no cuadra, no instala nada.

```bash
sudo bash instalar-ventiladores.sh            # --quitar para desinstalar
```

## Uso

| Acción | Cómo |
|---|---|
| Traer al frente el widget del monitor activo | `Super+J` |
| Cambiar de modo | `Super+Shift+J` |
| Elegir mascotas y su monitor | `mascotas.json` (se aplica al guardar) |
| Ver las mascotas en acción | `qs -p ~/.config/widgets-escritorio ipc call widgets demo claude,codex,antigravity 15` |
| Abrir un juego en la NVIDIA | `bin/jugar` |

## Cómo se detecta cada IA

Dentro de herdr, el estado es exacto. Fuera de herdr se deduce: hay un proceso abierto y sus archivos de
conversación cambiaron en los últimos 15 segundos. Solo se miran las fechas, nunca el contenido.

Las mascotas son dibujos propios. Este proyecto no está afiliado a Anthropic, OpenAI ni Google.

## Licencia

[MIT](LICENSE)
