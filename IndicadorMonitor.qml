// Señala el monitor activo: línea fija arriba y un marco breve al cambiar.
// Capa Top: un juego a pantalla completa lo tapa. Deja pasar los clics.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

Scope {
    id: indicador

    required property ShellScreen modelData
    readonly property bool activo: Hyprland.focusedMonitor?.name === modelData.name

    onActivoChanged: {
        if (activo)
            destello.restart();
        else
            destello.complete();
    }

    PanelWindow {
        screen: indicador.modelData
        visible: indicador.activo
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "indicador-monitor"
        WlrLayershell.layer: WlrLayer.Top
        implicitHeight: 3
        mask: Region {}

        anchors {
            top: true
            left: true
            right: true
        }

        Rectangle {
            anchors.fill: parent
            color: Comun.cPrimario
            opacity: 0.45
        }
    }

    // Solo existe mientras dura el destello
    PanelWindow {
        screen: indicador.modelData
        visible: marco.opacity > 0
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "indicador-monitor"
        WlrLayershell.layer: WlrLayer.Top
        mask: Region {}

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Rectangle {
            id: marco

            anchors.fill: parent
            color: "transparent"
            opacity: 0
            border.width: 4
            border.color: Comun.cPrimario
        }
    }

    SequentialAnimation {
        id: destello

        PropertyAction {
            target: marco
            property: "opacity"
            value: 0.35
        }
        PauseAnimation {
            duration: 100
        }
        NumberAnimation {
            target: marco
            property: "opacity"
            to: 0
            duration: 400
            easing.type: Easing.OutCubic
        }
    }
}
