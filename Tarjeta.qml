// Ventana base de los widgets: arriba a la derecha de su monitor.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: ventana

    property string titulo
    property bool interactiva: false
    readonly property bool alFrente: Comun.frentes[screen?.name] ?? false
    default property alias contenido: columna.data

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "widgets-escritorio"
    WlrLayershell.layer: alFrente ? WlrLayer.Overlay : WlrLayer.Bottom
    implicitWidth: 340
    implicitHeight: tarjeta.height
    // Si no es interactiva, los clics pasan a lo que haya debajo
    mask: Region {
        item: ventana.interactiva ? tarjeta : null
    }

    anchors {
        top: true
        right: true
    }
    margins {
        top: 40
        right: 40
    }

    Rectangle {
        id: tarjeta

        width: 340
        height: columna.height + 40
        radius: 20
        color: Qt.alpha(Comun.cFondo, ventana.alFrente ? 0.97 : 0.92)
        border.width: 1
        border.color: Qt.alpha(Comun.cPrimario, 0.25)
        opacity: 0
        transform: Translate {
            id: desliz

            x: 60
        }
        Component.onCompleted: entrada.start()

        ParallelAnimation {
            id: entrada

            NumberAnimation {
                target: tarjeta
                property: "opacity"
                to: 1
                duration: 600
            }
            NumberAnimation {
                target: desliz
                property: "x"
                to: 0
                duration: 800
                easing.type: Easing.OutBack
            }
        }

        Column {
            id: columna

            x: 20
            y: 20
            width: 300
            spacing: 14

            Texto {
                text: ventana.titulo
                color: Comun.cTenue
            }
        }
    }
}
