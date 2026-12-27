// Calendario del mes. Queda detrás de Discord.
import QtQuick
import Quickshell

Tarjeta {
    id: panel

    titulo: "~/calendario $ hoy"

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
