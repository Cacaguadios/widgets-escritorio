pragma Singleton

// Ajustes, colores y datos que comparten todos los widgets.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: comun

    // ── Ajustes ──────────────────────────────────────────
    readonly property string pantallaSensores: "HDMI-A-2"
    readonly property string pantallaFranja: "DP-2"
    readonly property string pantallaCalendario: "eDP-1"
    readonly property string fuente: "JetBrainsMono Nerd Font"
    readonly property int tibio: 75
    readonly property int caliente: 88
    readonly property int rpmMax: 6000
    readonly property string carpetaFondos: Quickshell.env("HOME") + "/Pictures/Wallpapers/"
    // Fondos fijos por monitor. El resto sigue el fondo elegido en Caelestia (>wallpaper)
    readonly property var fondos: ({
            "DP-2": carpetaFondos + "poster-eva-00.png",
            "eDP-1": carpetaFondos + "escena-eva-02.png"
        })
    property string fondoCaelestia: ""

    // ── Datos ────────────────────────────────────────────
    property var datos: null
    property var histCpu: []
    property var histGpu: []
    property var agentes: ({})
    property var demo: null
    property var frentes: ({}) // monitores con su widget al frente
    property var tema: ({})
    property var mascotas: ({
            pantalla: "HDMI-A-2",
            claude: true,
            codex: true,
            antigravity: true
        })
    readonly property var nombres: ({
            claude: "Claude",
            codex: "Codex",
            antigravity: "Antigravity"
        })
    readonly property var colores: ({
            claude: "#e08a63",
            codex: "#5fd3b0",
            antigravity: "#7fa7ff"
        })

    // Siguen el perfil de energía, se cambie desde donde se cambie
    readonly property int perfil: PowerProfiles.profile
    readonly property string modo: perfil === PowerProfile.Performance ? "rendimiento" : perfil === PowerProfile.PowerSaver ? "ahorro" : "equilibrado"

    function color(nombre, respaldo) {
        return tema[nombre] ? "#" + tema[nombre] : respaldo;
    }
    readonly property color cFondo: color("surfaceContainerLow", "#111318")
    readonly property color cPista: color("surfaceContainerHighest", "#22262d")
    readonly property color cTexto: color("onSurface", "#e3e5ef")
    readonly property color cTenue: color("onSurfaceVariant", "#a8abb5")
    readonly property color cPrimario: color("primary", "#b4c7ed")
    readonly property color cTerciario: color("tertiary", "#eaddff")
    readonly property color cError: color("error", "#fa746f")

    function colorTemp(t, base) {
        return t === null || t < tibio ? base : t < caliente ? "#ffb86b" : cError;
    }
    function agregar(lista, valor) {
        return lista.concat([valor]).slice(-60);
    }
    function estadoDe(ia) {
        return (demo ?? agentes)[ia]?.estado ?? "cerrado";
    }
    function alternarFrente(monitor) {
        const f = Object.assign({}, frentes);
        f[monitor] = !f[monitor];
        frentes = f;
    }
    function leerJson(texto, poner) {
        try {
            poner(JSON.parse(texto));
        } catch (e) {} // archivo a medio escribir: llegará otro aviso
    }

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/caelestia/scheme.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: comun.leerJson(text(), j => comun.tema = j.colours)
    }

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/caelestia/wallpaper/path.txt"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const ruta = text().trim();
            if (ruta)
                comun.fondoCaelestia = ruta;
        }
    }

    FileView {
        path: Quickshell.shellDir + "/mascotas.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: comun.leerJson(text(), j => comun.mascotas = j)
    }

    Process {
        id: sensores

        running: true
        command: ["python3", "-I", Quickshell.shellDir + "/sensores.py"]
        stdout: SplitParser {
            onRead: linea => comun.leerJson(linea, d => {
                    comun.datos = d;
                    comun.histCpu = comun.agregar(comun.histCpu, d.cpu.temp);
                    comun.histGpu = comun.agregar(comun.histGpu, d.gpu.temp);
                })
        }
        onExited: {
            comun.datos = null;
            reinicio.start();
        }
    }

    Process {
        id: lectorAgentes

        running: true
        command: ["python3", "-I", Quickshell.shellDir + "/agentes.py"]
        stdout: SplitParser {
            onRead: linea => comun.leerJson(linea, d => comun.agentes = d)
        }
        onExited: {
            comun.agentes = {};
            reinicio.start();
        }
    }

    Timer {
        id: reinicio

        interval: 5000
        onTriggered: {
            sensores.running = true;
            lectorAgentes.running = true;
        }
    }
}
