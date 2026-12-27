// Una mascota con su accesorio según lo que esté haciendo.
import QtQuick

Item {
    id: mascota

    required property string ia
    property int punto: 5
    property string accion: "" // pelota, mando, dj, baila, laptop, charla, duerme
    property bool audifonos: false
    property bool parpadea: false
    property int paso: 0 // cuadro de las patas
    property int cuadro: 0 // cuadro del accesorio
    property real salto: 0
    property real giro: 0
    property string globo: ""
    property bool izquierda: false
    readonly property var dibujo: dibujos[ia]

    readonly property var dibujos: ({
            // Cangrejito naranja
            claude: {
                ojos: [[5, 3], [10, 3]],
                audifonos: [3, 0, 10],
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
                ojos: [],
                audifonos: [2, 1, 12],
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
                ojos: [[5, 3], [10, 3]],
                audifonos: [3, -1, 10],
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

    readonly property var objetos: ({
            laptop: {
                y: 6,
                paleta: {
                    g: "#8d94a6",
                    o: "#c9cede",
                    w: "#ffffff",
                    s: "#5c6274"
                },
                cuadros: [["oooooooooo", "oggggggggo", "ogggwwgggo", "oggggggggo", "ssssssssss"], ["oooooooooo", "oggggggggo", "ogggwwgggo", "oggggggggo", "ssssssssss"]]
            },
            mando: {
                y: 6,
                paleta: {
                    g: "#d8dce8",
                    s: "#9aa1b5",
                    k: "#2b2f3d",
                    r: "#ff6b6b",
                    v: "#6bdc8b"
                },
                cuadros: [[".gggggggg.", "gkggggggrg", "kkkgssgvgg", "gkggggggrg", "gg......gg"], [".gggggggg.", "gkggggggvg", "kkkgssgrgg", "gkggggggvg", "gg......gg"]]
            },
            dj: {
                y: 6,
                paleta: {
                    d: "#15151c",
                    w: "#6d7185",
                    r: "#ff6b6b",
                    b: "#4b3a63",
                    p: "#7d62a8",
                    y: "#ffd166",
                    v: "#6bdc8b",
                    s: "#c9cede"
                },
                cuadros: [["..dddd..s...dddd..", ".dwdddd.s..dwdddd.", ".ddrrdd.s..ddrrdd.", "..dddd......dddd..", "pppppppppppppppppp", "pbybvbpbbbbpbvbybp"], ["..dddd..s...dddd..", ".dddwdd.s..dddwdd.", ".ddrrdd.s..ddrrdd.", "..dddd......dddd..", "pppppppppppppppppp", "pbvbybpbbbbpbybvbp"]]
            }
        })
    readonly property var objeto: objetos[accion] ?? null

    width: 16 * punto
    height: 11 * punto

    Item {
        id: cuerpo

        width: parent.width
        height: parent.height
        y: -mascota.salto
        rotation: mascota.giro
        transformOrigin: Item.Bottom

        Repeater {
            model: 2

            Pixel {
                required property int index

                punto: mascota.punto
                filas: mascota.dibujo.cuerpo.concat(mascota.dibujo.patas[index])
                paleta: mascota.dibujo.paleta
                visible: mascota.paso % 2 === index
                transform: Scale {
                    origin.x: mascota.width / 2
                    xScale: mascota.izquierda && mascota.ia !== "codex" ? -1 : 1 // su pantalla tiene texto
                }
            }
        }

        // Párpados
        Repeater {
            model: mascota.dibujo.ojos

            Rectangle {
                required property var modelData

                visible: mascota.parpadea || mascota.accion === "duerme"
                x: modelData[0] * mascota.punto
                y: modelData[1] * mascota.punto
                width: mascota.punto
                height: mascota.punto * 1.5
                color: mascota.dibujo.paleta.a
            }
        }

        // Audífonos
        Item {
            readonly property var m: mascota.dibujo.audifonos

            visible: mascota.audifonos
            x: m[0] * mascota.punto
            y: m[1] * mascota.punto
            width: m[2] * mascota.punto

            Rectangle {
                width: parent.width
                height: mascota.punto
                color: "#2b2f3d"
            }
            Repeater {
                model: 2

                Rectangle {
                    required property int index

                    x: index ? parent.width - mascota.punto : -mascota.punto
                    y: mascota.punto
                    width: mascota.punto * 2
                    height: mascota.punto * 3
                    radius: 2
                    color: "#ff6b8b"
                    border.width: 1
                    border.color: "#2b2f3d"
                }
            }
            // Micrófono, solo en llamada
            Rectangle {
                visible: mascota.accion === "charla"
                x: 0
                y: mascota.punto * 4.4
                width: mascota.punto * 3
                height: mascota.punto * 0.8
                color: "#2b2f3d"
            }
        }
    }

    Loader {
        active: mascota.objeto !== null
        anchors.horizontalCenter: parent.horizontalCenter
        y: (mascota.objeto?.y ?? 0) * mascota.punto - (mascota.accion === "mando" ? mascota.salto : 0)
        sourceComponent: Item {
            width: a.width
            height: a.height

            Pixel {
                id: a

                punto: mascota.punto
                filas: mascota.objeto.cuadros[0]
                paleta: mascota.objeto.paleta
                visible: mascota.cuadro % 2 === 0
            }
            Pixel {
                punto: mascota.punto
                filas: mascota.objeto.cuadros[1]
                paleta: mascota.objeto.paleta
                visible: mascota.cuadro % 2 === 1
            }
        }
    }

    Rectangle {
        visible: mascota.globo !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        y: -32 - mascota.salto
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
