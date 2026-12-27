pragma Singleton

// Qué estás haciendo. Todo llega por eventos: no consulta nada periódicamente.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Wayland

Singleton {
    id: actividad

    // Se busca en el nombre de la ventana (hyprctl clients, campo "class"). Los lanzadores no cuentan
    readonly property var esJuego: /^(steam_app_\d|gamescope|cs2$|dota2|hl2_linux|sober|org\.vinegarhq\.sober|roblox|retroarch|org\.libretro|dolphin-emu|pcsx2|rpcs3|ryujinx|osu!?$|factorio|terraria|stardew)|^(?!.*launcher).*minecraft|overwatch|\.exe$/i
    readonly property var esEditor: /^(code|code-oss|cursor|antigravity.*|jetbrains-.*|foot|kitty|konsole|dev\.zed.*)$/i

    readonly property var ventanas: ToplevelManager.toplevels.values
    readonly property bool jugando: ventanas.some(v => esJuego.test(v.appId ?? ""))
    readonly property bool musica: Mpris.players.values.some(p => p.isPlaying)
    // En llamada: Discord tiene el micrófono abierto. Tenerlo solo abierto no cuenta
    readonly property bool discord: Pipewire.nodes.values.some(n => n.isStream && !n.isSink && /webrtc voiceengine|discord|vesktop/i.test(n.name ?? ""))
    readonly property bool editando: esEditor.test(ToplevelManager.activeToplevel?.appId ?? "")
    readonly property bool iaTrabajando: ["claude", "codex", "antigravity"].some(ia => Comun.estadoDe(ia) === "trabajando")
    property bool editorReciente: false
    readonly property bool programando: editando || editorReciente || iaTrabajando

    property var demo: null
    // Por prioridad: si hay más de tres, se muestran las primeras
    readonly property var lista: demo ?? [["juego", jugando], ["discord", discord], ["musica", musica], ["codigo", programando]].filter(a => a[1]).map(a => a[0])

    // Con un juego (aunque sea en ventana) o algo en pantalla completa ahí, las mascotas se mudan a la franja
    readonly property bool escenarioTapado: ventanas.some(v => (v.fullscreen || esJuego.test(v.appId ?? "")) && v.screens.some(s => s.name === Comun.mascotas.pantalla))

    // Cambiar un momento de ventana no cuenta como dejar de programar
    onEditandoChanged: {
        if (editando) {
            editorReciente = true;
            pausa.stop();
        } else {
            pausa.restart();
        }
    }

    Timer {
        id: pausa

        interval: 60000
        onTriggered: actividad.editorReciente = false
    }
}
