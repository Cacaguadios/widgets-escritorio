// Franja fija arriba del monitor vertical: música y estado de las IA.
// Reserva su espacio, así las ventanas se acomodan debajo y nunca la tapan.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland

PanelWindow {
    id: franja

    readonly property int alto: 128
    readonly property var reproductores: Mpris.players.values
    readonly property var actual: reproductores.find(p => p.isPlaying) ?? reproductores[0] ?? null

    color: "transparent"
    exclusiveZone: alto
    implicitHeight: alto
    WlrLayershell.namespace: "widgets-franja"
    WlrLayershell.layer: WlrLayer.Bottom

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: 20
        left: 74 // libra la barra lateral de Caelestia
        right: 24
    }

    SystemClock {
        id: reloj

        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Qt.alpha(Comun.cFondo, 0.92)
        border.width: 1
        border.color: Qt.alpha(Comun.cPrimario, 0.25)

        // ── Música ───────────────────────────────────────
        Rectangle {
            id: portada

            x: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 100
            height: 100
            radius: 12
            color: Comun.cPista

            Texto {
                anchors.centerIn: parent
                text: "󰎆"
                font.pixelSize: 38
                color: Comun.cTenue
            }
            Image {
                anchors.fill: parent
                source: franja.actual?.trackArtUrl ?? ""
                sourceSize: Qt.size(200, 200)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            anchors.left: portada.right
            anchors.leftMargin: 18
            anchors.right: ias.left
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Texto {
                width: parent.width
                elide: Text.ElideRight
                font.bold: true
                font.pixelSize: 16
                text: franja.actual?.trackTitle || "Nada sonando"
            }
            Texto {
                width: parent.width
                elide: Text.ElideRight
                color: Comun.cTenue
                text: franja.actual?.trackArtist || " "
            }
            Row {
                spacing: 30

                Boton {
                    text: "󰒮"
                    activo: franja.actual?.canGoPrevious ?? false
                    onPulsado: franja.actual.previous()
                }
                Boton {
                    text: franja.actual?.isPlaying ? "󰏤" : "󰐊"
                    activo: franja.actual?.canTogglePlaying ?? false
                    onPulsado: franja.actual.togglePlaying()
                }
                Boton {
                    text: "󰒭"
                    activo: franja.actual?.canGoNext ?? false
                    onPulsado: franja.actual.next()
                }
            }
        }

        // ── IA ───────────────────────────────────────────
        Row {
            id: ias

            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter

            Repeater {
                model: ["claude", "codex", "antigravity"]

                Item {
                    id: ia

                    required property string modelData
                    readonly property string estado: Comun.estadoDe(modelData)

                    width: 126
                    height: 100
                    opacity: estado === "cerrado" && !Actividad.escenarioTapado ? 0.4 : 1

                    Mascota {
                        visible: !Actividad.escenarioTapado
                        ia: ia.modelData
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 8
                        punto: 3
                        audifonos: Actividad.musica
                        ojos: ia.estado === "cerrado" ? "cerrado" : ia.estado === "espera" ? "feliz" : "abierto"
                        accion: ia.estado === "trabajando" ? "laptop" : ""
                    }
                    Texto {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 62
                        text: Comun.nombres[ia.modelData]
                        font.bold: true
                    }
                    Texto {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 81
                        font.pixelSize: 11
                        color: ia.estado === "espera" ? "#ffb86b" : ia.estado === "trabajando" ? Comun.colores[ia.modelData] : Comun.cTenue
                        text: {
                            if (ia.estado === "espera")
                                return "te necesita";
                            const desde = Comun.agentes[ia.modelData]?.desde;
                            if (ia.estado !== "trabajando" || !desde)
                                return ia.estado;
                            const min = Math.max(0, Math.floor((reloj.date.getTime() / 1000 - desde) / 60));
                            return "trabajando" + (min > 0 ? " " + min + " min" : "");
                        }
                    }
                }
            }
        }

        // Mientras un juego tapa su monitor, las mascotas siguen aquí
        Escena {
            visible: Actividad.escenarioTapado
            x: ias.x + (126 - 22 * punto) / 2
            y: ias.y - 5
            width: ias.width - 126 + 22 * punto
            height: 58
            punto: 3
            alturaPase: 14
            globos: false
        }
    }
}
