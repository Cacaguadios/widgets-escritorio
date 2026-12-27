import QtQuick

Texto {
    id: boton

    property bool activo: true
    signal pulsado

    font.pixelSize: 22
    opacity: activo ? 1 : 0.35
    color: zona.containsMouse && activo ? Comun.cPrimario : Comun.cTexto

    MouseArea {
        id: zona

        anchors.fill: parent
        anchors.margins: -8
        hoverEnabled: true
        enabled: boton.activo
        cursorShape: Qt.PointingHandCursor
        onClicked: boton.pulsado()
    }
}
