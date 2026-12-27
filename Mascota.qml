// Dibujo en pixel art de una mascota. Cada letra es un color de la paleta.
import QtQuick

Item {
    id: mascota

    required property string ia
    property int paso: 0
    property real salto: 0
    property string globo: ""
    property bool izquierda: false
    readonly property int punto: 5
    readonly property var dibujo: dibujos[ia]

    readonly property var dibujos: ({
            // Cangrejito naranja
            claude: {
                paleta: {
                    a: "#e08a63",
                    b: "#c26d48",
                    k: "#2a1a14"
                },
                cuerpo: ["................", "...aaaaaaaaaa...", "...aaaaaaaaaa...", "...aakaaaakaa...", "...aakaaaakaa...", ".aaaaaaaaaaaaaa.", ".aaaaaaaaaaaaaa.", "...aaaaaaaaaa...", "...bbbbbbbbbb..."],
                patas: [["....b.b..b.b....", "....b.b..b.b...."], ["...b.b....b.b...", "...b.b....b.b..."]]
            },
            // Robot con pantalla de terminal
            codex: {
                paleta: {
                    a: "#e8efec",
                    b: "#6f8a81",
                    k: "#10201b",
                    v: "#5fd3b0"
                },
                cuerpo: [".......vv.......", ".......bb.......", "..aaaaaaaaaaaa..", "..akkkkkkkkkka..", ".bakvkkkkkkkkab.", ".bakkvkkkkkkkab.", "..akvkkvvvkkka..", "..akkkkkkkkkka..", "..aaaaaaaaaaaa.."],
                patas: [["....bb....bb....", "....bb....bb...."], [".....bb..bb.....", "....bb....bb...."]]
            },
            // Platillo volador: flota, no camina
            antigravity: {
                paleta: {
                    a: "#7fa7ff",
                    b: "#b9ceff",
                    k: "#141c33",
                    p: "#8b6be0",
                    y: "#ffd166",
                    c: "#6fe3ff"
                },
                cuerpo: ["......bbbb......", "....baaaaaab....", "...baaaaaaaab...", "...aakaaaakaa...", "...aakaaaakaa...", "...aaaaaaaaaa...", ".pppppppppppppp.", "ppyppyppppyppypp", "..pppppppppppp.."],
                patas: [["....c..cc..c....", "................"], ["................", "....c..cc..c...."]]
            }
        })

    width: 16 * punto
    height: 11 * punto

    // Se pintan una sola vez; animar solo cambia cuál se ve
    Repeater {
        model: 2

        Canvas {
            id: lienzo

            required property int index

            y: -mascota.salto
            width: mascota.width
            height: mascota.height
            visible: mascota.paso % 2 === index
            transform: Scale {
                origin.x: mascota.width / 2
                xScale: mascota.izquierda && mascota.ia !== "codex" ? -1 : 1 // su pantalla tiene texto
            }
            onPaint: {
                const c = getContext("2d");
                c.reset();
                const filas = mascota.dibujo.cuerpo.concat(mascota.dibujo.patas[index]);
                filas.forEach((fila, y) => {
                    for (let x = 0; x < fila.length; x++) {
                        const tono = mascota.dibujo.paleta[fila[x]];
                        if (tono) {
                            c.fillStyle = tono;
                            c.fillRect(x * mascota.punto, y * mascota.punto, mascota.punto, mascota.punto);
                        }
                    }
                });
            }
        }
    }

    Rectangle {
        visible: mascota.globo !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        y: -30 - mascota.salto
        width: letra.width + 18
        height: 24
        radius: 8
        color: Comun.cFondo
        border.width: 2
        border.color: Comun.colores[mascota.ia]

        Texto {
            id: letra

            anchors.centerIn: parent
            text: mascota.globo
            font.bold: true
        }
    }
}
