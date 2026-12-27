import QtQuick

Row {
    id: fila

    property string nombre
    property var rpm: null
    property color tono
    property bool girar: false

    spacing: 10
    height: 26

    Texto {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰈐"
        font.pixelSize: 22
        color: fila.rpm === null ? Comun.cTenue : fila.tono

        // Gira según los RPM reales, solo con el panel al frente (Super+J): animarlo siempre calienta la CPU
        Timer {
            running: fila.girar && (fila.rpm ?? 0) > 0
            interval: 40
            repeat: true
            onTriggered: parent.rotation = (parent.rotation + 5 + 20 * fila.rpm / Comun.rpmMax) % 360
        }
    }
    Texto {
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        text: fila.nombre
        color: Comun.cTenue
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 116
        height: 6
        radius: 3
        color: Comun.cPista

        Rectangle {
            height: parent.height
            radius: 3
            color: fila.tono
            width: parent.width * Math.min(1, (fila.rpm ?? 0) / Comun.rpmMax)

            Behavior on width {
                NumberAnimation {
                    duration: 700
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
    Texto {
        anchors.verticalCenter: parent.verticalCenter
        width: 84
        horizontalAlignment: Text.AlignRight
        text: fila.rpm === null ? "sin lectura" : fila.rpm + " rpm"
        font.pixelSize: fila.rpm === null ? 11 : 13
    }
}
