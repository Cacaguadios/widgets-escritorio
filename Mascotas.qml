// Escenario de las mascotas sobre el escritorio. Deja pasar los clics.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: ventana

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "widgets-mascotas"
    WlrLayershell.layer: WlrLayer.Top
    implicitWidth: 480
    implicitHeight: 200
    visible: !Actividad.escenarioTapado // con un juego a pantalla completa siguen en la franja
    mask: Region {}

    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: 12
        right: 40
    }

    Escena {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        activa: ventana.visible
    }
}
