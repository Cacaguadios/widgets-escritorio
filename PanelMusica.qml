// Lo que suena, con controles, y calendario del mes.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Tarjeta {
    id: panel

    titulo: "~/musica $ sonando"
    interactiva: true

    readonly property var reproductores: Mpris.players.values
    readonly property var actual: reproductores.find(p => p.isPlaying) ?? reproductores[0] ?? null

    component Boton: Texto {
        id: boton

        property bool activo: true
        signal pulsado

        font.pixelSize: 22
        opacity: activo ? 1 : 0.35
        color: zona.containsMouse && activo ? Comun.cPrimario : Comun.cTexto

        MouseArea {
            id: zona

            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            enabled: boton.activo
            cursorShape: Qt.PointingHandCursor
            onClicked: boton.pulsado()
        }
    }

    Row {
        spacing: 14

        Rectangle {
            width: 84
            height: 84
            radius: 12
            color: Comun.cPista

            Texto {
                anchors.centerIn: parent
                text: "󰎆"
                font.pixelSize: 34
                color: Comun.cTenue
            }
            Image {
                anchors.fill: parent
                source: panel.actual?.trackArtUrl ?? ""
                sourceSize: Qt.size(168, 168)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            width: 202
            spacing: 6

            Texto {
                width: parent.width
                elide: Text.ElideRight
                font.bold: true
                font.pixelSize: 14
                text: panel.actual?.trackTitle || "Nada sonando"
            }
            Texto {
                width: parent.width
                elide: Text.ElideRight
                color: Comun.cTenue
                text: panel.actual?.trackArtist || " "
            }
            Row {
                spacing: 26

                Boton {
                    text: "󰒮"
                    activo: panel.actual?.canGoPrevious ?? false
                    onPulsado: panel.actual.previous()
                }
                Boton {
                    text: panel.actual?.isPlaying ? "󰏤" : "󰐊"
                    activo: panel.actual?.canTogglePlaying ?? false
                    onPulsado: panel.actual.togglePlaying()
                }
                Boton {
                    text: "󰒭"
                    activo: panel.actual?.canGoNext ?? false
                    onPulsado: panel.actual.next()
                }
            }
        }
    }

    Rectangle {
        width: 300
        height: 1
        color: Comun.cPista
    }

    SystemClock {
        id: reloj

        precision: SystemClock.Hours
    }

    Texto {
        readonly property string mes: reloj.date.toLocaleDateString(Qt.locale("es_MX"), "MMMM yyyy")

        text: mes.charAt(0).toUpperCase() + mes.slice(1)
        color: Comun.cPrimario
        font.bold: true
    }

    Grid {
        id: calendario

        readonly property int anio: reloj.date.getFullYear()
        readonly property int mes: reloj.date.getMonth()
        readonly property int hueco: (new Date(anio, mes, 1).getDay() + 6) % 7 // la semana empieza en lunes
        readonly property int dias: new Date(anio, mes + 1, 0).getDate()

        columns: 7

        Repeater {
            model: ["L", "M", "M", "J", "V", "S", "D"]

            Texto {
                required property string modelData

                width: 42
                height: 24
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Comun.cTenue
            }
        }
        Repeater {
            model: calendario.hueco + calendario.dias

            Rectangle {
                id: dia

                required property int index
                readonly property int numero: index - calendario.hueco + 1
                readonly property bool hoy: numero === reloj.date.getDate()

                width: 42
                height: 28
                radius: 14
                color: hoy ? Comun.cPrimario : "transparent"

                Texto {
                    anchors.centerIn: parent
                    text: dia.numero > 0 ? dia.numero : ""
                    font.bold: dia.hoy
                    color: dia.hoy ? Comun.cFondo : Comun.cTexto
                }
            }
        }
    }
}
