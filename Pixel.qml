// Dibujo en pixel art: cada letra es un color de la paleta. Se pinta una sola vez.
import QtQuick

Canvas {
    id: lienzo

    required property var filas
    required property var paleta
    property int punto: 5

    width: filas[0].length * punto
    height: filas.length * punto
    onPuntoChanged: requestPaint()
    onFilasChanged: requestPaint()
    onPaint: {
        const c = getContext("2d");
        c.reset();
        filas.forEach((fila, y) => {
            for (let x = 0; x < fila.length; x++) {
                const tono = paleta[fila[x]];
                if (tono) {
                    c.fillStyle = tono;
                    c.fillRect(x * punto, y * punto, punto, punto);
                }
            }
        });
    }
}
