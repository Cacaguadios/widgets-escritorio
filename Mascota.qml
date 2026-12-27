// Una mascota armada por piezas: cuerpo, cara, brazos, patas y accesorio.
// Escena.qml mueve las piezas; aquí solo se dibujan.
import QtQuick

Item {
    id: mascota

    required property string ia
    property int punto: 4
    property string accion: "" // pelota, mando, dj, baila, laptop, charla, duerme
    property bool audifonos: false

    // Pose
    property real salto: 0
    property real giro: 0
    property real aplaste: 0 // positivo: se achata; negativo: se estira
    property real pasos: -1 // fase de la caminata; -1 quieta
    property real brazoIzq: 0 // de -1 (abajo) a 1 (arriba)
    property real brazoDer: 0
    property real mirada: 0 // de -1 a 1
    property string ojos: "abierto" // abierto, feliz, cerrado
    property bool habla: false
    property real disco: 0 // grados
    property real luces: 0
    property string globo: ""

    readonly property var d: dibujos[ia]
    readonly property var dibujos: ({
            // Cangrejito
            claude: {
                paleta: {
                    h: "#f6b08c",
                    a: "#e58f68",
                    b: "#c26d48",
                    c: "#f7a48e"
                },
                cuerpo: ["....hhhhhhhhhhhhhh....", "....haaaaaaaaaaaab....", "....haaaaaaaaaaaab....", "....haaaaaaaaaaaab....", "....haaaaaaaaaaaab....", "....haaaaaaaaaaaab....", "....haaaaaaaaaaaab....", "....hccaaaaaaaaccb....", "....haaaaaaaaaaaab....", "....haaaaaaaaaaaab....", "....aaaaaaaaaaaabb....", "....bbbbbbbbbbbbbb...."],
                patas: [5, 8, 12, 15],
                anchoPata: 2,
                ojosX: [7, 13],
                ojosY: 3,
                tinta: "#2a1a14",
                cabeza: [4, 14, 0]
            },
            // Robot
            codex: {
                paleta: {
                    h: "#ffffff",
                    a: "#dfe9e5",
                    b: "#9fb5ad",
                    k: "#0f1f1a",
                    j: "#1c3a31",
                    v: "#5fd3b0"
                },
                cuerpo: ["...hhhhhhhhhhhhhhhh...", "..haaaaaaaaaaaaaaaab..", "..hakkkkkkkkkkkkkkab..", "..hakjjjkkkkkkkkkkab..", "..hakjkkkkkkkkkkkkab..", "..hakkkkkkkkkkkkkkab..", "..hakkkkkkkkkkkkkkab..", "..hakkkkkkkkkkkkkkab..", "..hakkkkkkkkkkkkkkab..", "..haaaaaaaaaaaaaaaab..", "..aaaaaaaaaaaavavaab..", "...bbbbbbbbbbbbbbbb..."],
                patas: [5, 14],
                anchoPata: 3,
                ojosX: [7, 13],
                ojosY: 4,
                tinta: "#5fd3b0",
                cabeza: [2, 18, 0]
            },
            // Platillo volador
            antigravity: {
                paleta: {
                    g: "#c9dbff",
                    w: "#eaf1ff",
                    a: "#86adff",
                    b: "#6a8ee6",
                    q: "#b79bf5",
                    p: "#8f70e0",
                    r: "#6a4fb8"
                },
                cuerpo: [".......gggggggg.......", ".....ggwwaaaaaagg.....", "....gwwaaaaaaaaaag....", "....gwaaaaaaaaaaag....", "....gaaaaaaaaaaaag....", "....gaaaaaaaaaaaag....", "....gaaaaaaaaaaabg....", "....gaaaaaaaaaabbg....", "..qqqqqqqqqqqqqqqqqq..", "qqpppppppppppppppppprr", "qppppppppppppppppppppr", "..rrrrrrrrrrrrrrrrrr.."],
                patas: [],
                anchoPata: 0,
                ojosX: [7, 13],
                ojosY: 3,
                tinta: "#141c33",
                cabeza: [4, 14, 0]
            }
        })
    readonly property var formasOjo: ({
            abierto: ["kk", "kk", "kk"],
            feliz: [".kk.", "k..k"],
            cerrado: ["kkk"]
        })

    width: 22 * punto
    height: 15 * punto

    // Sombra en el suelo: se encoge al saltar
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: mascota.height - mascota.punto
        width: mascota.punto * Math.max(8, 18 - mascota.salto / mascota.punto)
        height: mascota.punto * 1.6
        radius: height / 2
        color: "#000000"
        opacity: Math.max(0.12, 0.35 - mascota.salto / mascota.punto * 0.02)
    }

    // Rayo del platillo
    Rectangle {
        visible: mascota.ia === "antigravity"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 11.5 * mascota.punto - mascota.salto
        width: 9 * mascota.punto
        height: Math.max(0, mascota.height - y)
        opacity: 0.35 + 0.15 * Math.sin(mascota.luces * 3)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#9fe8ff"
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }

    Item {
        id: cuerpo

        width: parent.width
        height: parent.height
        y: -mascota.salto
        rotation: mascota.giro
        transformOrigin: Item.Bottom
        transform: Scale {
            origin.x: cuerpo.width / 2
            origin.y: cuerpo.height
            xScale: 1 + mascota.aplaste
            yScale: 1 - mascota.aplaste
        }

        // Patas, detrás del cuerpo
        Repeater {
            model: mascota.d.patas

            Pixel {
                required property int index
                required property var modelData

                punto: mascota.punto
                filas: Array(5).fill("b".repeat(mascota.d.anchoPata))
                paleta: mascota.d.paleta
                x: modelData * punto
                y: 10 * punto - (mascota.pasos < 0 ? 0 : Math.max(0, Math.sin(mascota.pasos + index * Math.PI)) * 2 * punto)
            }
        }

        // Antena del robot
        Pixel {
            visible: mascota.ia === "codex"
            punto: mascota.punto
            filas: ["vv", "vv", "b.", "b."]
            paleta: mascota.dibujos.codex.paleta
            x: 10.5 * punto
            y: -4 * punto
            rotation: 8 * Math.sin(mascota.luces * 4)
            transformOrigin: Item.Bottom
        }

        Pixel {
            punto: mascota.punto
            filas: mascota.d.cuerpo
            paleta: mascota.d.paleta
        }

        // Luces del platillo
        Repeater {
            model: mascota.ia === "antigravity" ? 5 : 0

            Rectangle {
                required property int index

                x: (2 + index * 4) * mascota.punto
                y: 9.5 * mascota.punto
                width: mascota.punto * 1.6
                height: width
                radius: width / 2
                color: Math.floor(mascota.luces * 3) % 5 === index ? "#fff3c4" : "#ffc23d"
            }
        }

        // Cara
        Repeater {
            model: mascota.d.ojosX

            Pixel {
                id: ojo

                required property var modelData

                punto: mascota.punto
                borde: ""
                filas: mascota.formasOjo[mascota.ojos]
                paleta: ({
                        k: mascota.d.tinta
                    })
                x: (modelData + 1 + mascota.mirada * 1.2) * punto - width / 2
                y: (mascota.d.ojosY + 1.5) * punto - height / 2

                Rectangle {
                    visible: mascota.ojos === "abierto"
                    width: mascota.punto
                    height: mascota.punto
                    color: "#ffffff"
                }
            }
        }
        Rectangle {
            x: 11 * mascota.punto - width / 2 + mascota.mirada * mascota.punto
            y: (mascota.d.ojosY + 3.7) * mascota.punto
            width: mascota.punto * 2
            height: mascota.punto * (mascota.habla ? 1.8 : 0.8)
            radius: mascota.habla ? mascota.punto * 0.6 : 0
            color: mascota.d.tinta
        }

        // Audífonos
        Item {
            visible: mascota.audifonos
            x: mascota.d.cabeza[0] * mascota.punto
            width: mascota.d.cabeza[1] * mascota.punto

            Rectangle {
                y: -1.6 * mascota.punto
                width: parent.width
                height: 2 * mascota.punto
                radius: mascota.punto
                color: "#3a3f55"
                border.width: 1
                border.color: "#1b1722"
            }
            Repeater {
                model: 2

                Rectangle {
                    required property int index

                    x: index ? parent.width - mascota.punto : -2 * mascota.punto
                    y: 2 * mascota.punto
                    width: 3 * mascota.punto
                    height: 5 * mascota.punto
                    radius: mascota.punto
                    color: "#ff5c7f"
                    border.width: Math.max(1, mascota.punto / 2)
                    border.color: "#1b1722"

                    Rectangle {
                        x: index ? 0 : parent.width - width
                        y: -2.5 * mascota.punto
                        width: mascota.punto * 1.4
                        height: 3 * mascota.punto
                        color: "#3a3f55"
                        z: -1
                    }
                    Rectangle {
                        x: mascota.punto * 0.8
                        y: mascota.punto * 0.8
                        width: mascota.punto * 0.7
                        height: mascota.punto * 2
                        radius: width / 2
                        color: "#ffb3c4"
                    }
                }
            }
            // Micrófono, solo en llamada
            Rectangle {
                visible: mascota.accion === "charla"
                x: 0
                y: 6.6 * mascota.punto
                width: 4 * mascota.punto
                height: mascota.punto * 0.8
                color: "#3a3f55"

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width - width / 2
                    width: mascota.punto * 1.8
                    height: width
                    radius: width / 2
                    color: "#1b1722"
                }
            }
        }

        // Control de juego, sujeto con las manos
        Pixel {
            visible: mascota.accion === "mando"
            punto: mascota.punto
            anchors.horizontalCenter: parent.horizontalCenter
            y: 9 * punto
            filas: [".hhhh....hhhh.", "hggkgggggggrgg", "hgkkkgssssygvg", "hggkgggggggbgg", "hgggg....ggggs", ".gg........gs."]
            paleta: ({
                    h: "#ffffff",
                    g: "#dfe3ee",
                    s: "#a9b0c4",
                    k: "#2b2f3d",
                    r: "#ff6b6b",
                    v: "#6bdc8b",
                    y: "#ffd166",
                    b: "#6fb7ff"
                })
        }

        // Brazos
        Repeater {
            model: 2

            Pixel {
                required property int index
                readonly property real alza: index ? mascota.brazoDer : mascota.brazoIzq

                punto: mascota.punto
                filas: ["aaaa", "bbbb"]
                paleta: ({
                        a: mascota.ia === "antigravity" ? "#b79bf5" : mascota.d.paleta.a,
                        b: mascota.ia === "antigravity" ? "#8f70e0" : mascota.d.paleta.b
                    })
                x: (index ? (mascota.d.cabeza[0] + mascota.d.cabeza[1] - 1) : mascota.d.cabeza[0] - 3) * punto
                y: 7 * punto
                rotation: (index ? -1 : 1) * alza * 65
                transformOrigin: index ? Item.Left : Item.Right
                z: mascota.accion === "mando" ? 1 : -1
            }
        }
    }

    // Laptop: queda baja para que se vea la cara
    Pixel {
        visible: mascota.accion === "laptop"
        punto: mascota.punto
        anchors.horizontalCenter: parent.horizontalCenter
        y: 9 * punto
        filas: ["hhhhhhhhhhhhhh", "hggggggggggggs", "hgggggllgggggs", "hggggllllggggs", "hgggggllgggggs", "ssssssssssssss"]
        paleta: ({
                h: "#dfe4f2",
                g: "#aab2c8",
                s: "#7a8299",
                l: Comun.colores[mascota.ia]
            })
    }

    // Tocadiscos: mesa con dos platos que giran
    Item {
        visible: mascota.accion === "dj"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8.5 * mascota.punto
        width: 26 * mascota.punto
        height: 6.5 * mascota.punto

        Rectangle {
            anchors.fill: parent
            radius: mascota.punto
            color: "#574177"
            border.width: Math.max(2, mascota.punto / 2)
            border.color: "#1b1722"

            Rectangle {
                x: mascota.punto
                y: mascota.punto * 0.6
                width: parent.width - 2 * mascota.punto
                height: mascota.punto * 0.6
                color: "#8b6bc0"
            }
        }
        Repeater {
            model: 2

            Rectangle {
                required property int index

                x: (index ? 18.2 : 1.2) * mascota.punto
                y: -1.2 * mascota.punto
                width: 6.6 * mascota.punto
                height: width
                radius: width / 2
                color: "#17171f"
                border.width: 1
                border.color: "#000000"
                rotation: mascota.disco * (index ? -1 : 1)

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.68
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: "#4a4a5e"
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.38
                    height: width
                    radius: width / 2
                    color: index ? "#5fd3b0" : "#ff6b6b"
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.08
                    width: mascota.punto * 0.5
                    height: parent.height * 0.24
                    color: "#d6d6e6"
                }
            }
        }
        // Ecualizador
        Repeater {
            model: 5

            Rectangle {
                required property int index

                x: (9.2 + index * 1.6) * mascota.punto
                y: 5.4 * mascota.punto - height
                width: mascota.punto
                height: mascota.punto * (1 + 2.6 * Math.abs(Math.sin(mascota.luces * (4 + index * 0.7) + index * 2)))
                color: ["#5fd3b0", "#8fe07a", "#ffd166", "#ff9f5c", "#ff6b6b"][index]
            }
        }
    }

    // Globo de texto con su piquito
    Item {
        visible: mascota.globo !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        y: -7 * mascota.punto - 24 - mascota.salto
        width: letra.width + 20
        height: 26

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - 7
            width: 10
            height: 10
            rotation: 45
            color: Comun.colores[mascota.ia]
        }
        Rectangle {
            anchors.fill: parent
            radius: 9
            color: Comun.cFondo
            border.width: 2
            border.color: Comun.colores[mascota.ia]
        }
        Texto {
            id: letra

            anchors.centerIn: parent
            text: mascota.globo
            font.bold: true
        }
    }
}
