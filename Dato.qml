import QtQuick

Item {
    property string clave
    property string valor

    width: 300
    height: 20

    Texto {
        text: "› " + parent.clave
        color: Comun.cPrimario
    }
    Texto {
        anchors.right: parent.right
        text: parent.valor
    }
}
