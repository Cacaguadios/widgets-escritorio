// Estado de las IA, programas que más CPU usan y red.
import QtQuick
import Quickshell

Tarjeta {
    id: panel

    titulo: "~/agentes $ estado"

    function velocidad(b) {
        return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " KB/s";
    }

    SystemClock {
        id: reloj

        precision: SystemClock.Minutes
    }

    Repeater {
        model: ["claude", "codex", "antigravity"]

        Column {
            id: fila

            required property string modelData
            readonly property var info: Comun.agentes[modelData] ?? null
            readonly property string estado: Comun.estadoDe(modelData)

            width: 300
            spacing: 2

            Item {
                width: 300
                height: 20

                Rectangle {
                    y: 5
                    width: 9
                    height: 9
                    radius: 5
                    color: fila.estado === "cerrado" ? Comun.cPista : fila.estado === "espera" ? "#ffb86b" : Comun.colores[fila.modelData]
                }
                Texto {
                    x: 20
                    text: Comun.nombres[fila.modelData]
                    font.bold: true
                    color: fila.estado === "cerrado" ? Comun.cTenue : Comun.cTexto
                }
                Texto {
                    anchors.right: parent.right
                    color: fila.estado === "espera" ? "#ffb86b" : Comun.cTenue
                    text: {
                        if (fila.estado === "espera")
                            return "te necesita";
                        if (fila.estado !== "trabajando" || !fila.info)
                            return fila.estado;
                        const min = Math.max(0, Math.floor((reloj.date.getTime() / 1000 - fila.info.desde) / 60));
                        return "trabajando" + (min > 0 ? " · " + min + " min" : "");
                    }
                }
            }
            Texto {
                x: 20
                width: 280
                visible: text !== ""
                text: fila.info?.tarea ?? ""
                elide: Text.ElideRight
                color: Comun.cTenue
                font.pixelSize: 11
            }
        }
    }

    Rectangle {
        width: 300
        height: 1
        color: Comun.cPista
    }

    Column {
        spacing: 4

        Repeater {
            model: 5

            Dato {
                required property int index
                readonly property var p: Comun.datos?.procesos[index] ?? null

                clave: p?.nombre ?? "--"
                valor: p ? p.uso.toFixed(0) + "%" : ""
            }
        }
    }

    Dato {
        clave: "red"
        valor: Comun.datos ? "↓ " + panel.velocidad(Comun.datos.red.baja) + "  ↑ " + panel.velocidad(Comun.datos.red.sube) : "--"
    }
}
