//@ pragma UseQApplication
// Widgets de escritorio para Hyprland + Caelestia. Ajustes en Comun.qml.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland

ShellRoot {
    id: raiz

    function pantallas(nombre) {
        return Quickshell.screens.filter(s => s.name === nombre);
    }

    // ── Modos ────────────────────────────────────────────
    // Equilibrado: con efectos. Rendimiento y Ahorro: modo juego de Caelestia.
    Connections {
        target: Comun

        function onPerfilChanged() {
            aplicarModo.restart();
        }
    }

    Timer {
        id: aplicarModo

        running: true
        interval: 1500 // espera al valor real del perfil al arrancar
        onTriggered: {
            const orden = Comun.perfil === PowerProfile.Balanced ? "disable" : "enable";
            // Al iniciar sesión Caelestia puede tardar en responder
            Quickshell.execDetached(["sh", "-c", "for i in 1 2 3 4 5; do qs -c caelestia ipc call gameMode " + orden + " && break; sleep 2; done"]);
        }
    }

    Timer {
        id: finDemo

        onTriggered: {
            Comun.demo = null;
            Actividad.demo = null;
        }
    }

    IpcHandler {
        target: "widgets"

        function siguienteModo(): void {
            const p = Comun.perfil;
            PowerProfiles.profile = p === PowerProfile.PowerSaver ? PowerProfile.Balanced : p === PowerProfile.Balanced ? PowerProfile.Performance : PowerProfile.PowerSaver;
        }

        function verModo(): string {
            return Comun.modo;
        }

        // Trae al frente el widget del monitor donde estás
        function alternar(): void {
            Comun.alternarFrente(Hyprland.focusedMonitor?.name ?? Comun.pantallaSensores);
        }

        function alternarEn(monitor: string): void {
            Comun.alternarFrente(monitor);
        }

        // Simula IAs trabajando: demo "claude,codex" 15
        function demo(ias: string, segundos: int): void {
            const d = {};
            for (const ia of ias.split(","))
                d[ia] = {
                    estado: "trabajando"
                };
            Comun.demo = d;
            finDemo.interval = segundos * 1000;
            finDemo.restart();
        }

        // Simula actividades: actividad "juego,musica" 15. Opciones: juego, discord, musica, codigo
        function actividad(lista: string, segundos: int): void {
            Actividad.demo = lista === "nada" ? [] : lista.split(",");
            finDemo.interval = segundos * 1000;
            finDemo.restart();
        }

        function verActividad(): string {
            return Actividad.lista.join(", ") || "nada";
        }

        function verAgentes(): string {
            return JSON.stringify(Comun.agentes);
        }
    }

    // ── Fondos ───────────────────────────────────────────
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: fondo

            required property ShellScreen modelData
            readonly property string ruta: Comun.fondos[modelData.name] ?? Comun.fondoCaelestia

            screen: modelData
            color: "black"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "fondo-escritorio"
            WlrLayershell.layer: WlrLayer.Background
            mask: Region {}

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Image {
                anchors.fill: parent
                source: fondo.ruta ? "file://" + fondo.ruta : ""
                sourceSize: Qt.size(fondo.width, fondo.height)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 800
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    // ── Monitor activo: línea y destello ─────────────────
    Variants {
        model: Quickshell.screens

        IndicadorMonitor {}
    }

    // ── Un widget distinto en cada monitor ───────────────
    Variants {
        model: raiz.pantallas(Comun.pantallaSensores)

        PanelSensores {
            required property ShellScreen modelData

            screen: modelData
        }
    }

    Variants {
        model: raiz.pantallas(Comun.pantallaFranja)

        Franja {
            required property ShellScreen modelData

            screen: modelData
        }
    }

    Variants {
        model: raiz.pantallas(Comun.pantallaCalendario)

        PanelCalendario {
            required property ShellScreen modelData

            screen: modelData
        }
    }

    Variants {
        model: raiz.pantallas(Comun.mascotas.pantalla)

        Mascotas {
            required property ShellScreen modelData

            screen: modelData
        }
    }
}
