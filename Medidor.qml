import QtQuick

Item {
    id: medidor

    property string nombre
    property var temp: null
    property string detalle
    property color base

    readonly property color tono: Comun.colorTemp(temp, base)
    property real valor: temp === null ? 0 : Math.min(1, temp / 100)

    width: 140
    height: 164

    Behavior on valor {
        NumberAnimation {
            duration: 700
            easing.type: Easing.OutCubic
        }
    }

    onValorChanged: arco.requestPaint()
    onTonoChanged: arco.requestPaint()

    Canvas {
        id: arco

        width: 140
        height: 140
        onPaint: {
            const c = getContext("2d");
            c.reset();
            c.lineWidth = 10;
            c.lineCap = "round";
            const ini = Math.PI * 0.75, largo = Math.PI * 1.5;
            c.strokeStyle = Comun.cPista;
            c.beginPath();
            c.arc(70, 70, 60, ini, ini + largo);
            c.stroke();
            if (medidor.valor > 0) {
                c.strokeStyle = medidor.tono;
                c.beginPath();
                c.arc(70, 70, 60, ini, ini + largo * medidor.valor);
                c.stroke();
            }
        }

        Connections {
            target: Comun

            function onTemaChanged() {
                arco.requestPaint();
            }
        }
    }

    Column {
        x: 0
        y: 38
        width: 140

        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            text: medidor.nombre
            color: Comun.cTenue
            font.pixelSize: 12
        }
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            text: medidor.temp === null ? "--" : Math.round(medidor.temp) + "°"
            font.pixelSize: 34
            font.bold: true
        }
    }
    Texto {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        text: medidor.detalle
        color: Comun.cTenue
        font.pixelSize: 12
    }
}
