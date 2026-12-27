// Dibujo en pixel art con contorno: cada letra es un color de la paleta.
// Se pinta una sola vez; las animaciones solo lo mueven, así que casi no gastan.
import QtQuick

Item {
    id: pixel

    required property var filas
    required property var paleta
    property int punto: 4
    property string borde: "#1b1722" // vacío: sin contorno

    width: filas[0].length * punto
    height: filas.length * punto

    Canvas {
        id: lienzo

        readonly property var cambios: [pixel.filas, pixel.paleta, pixel.punto, pixel.borde]

        x: -pixel.punto
        y: -pixel.punto
        width: pixel.width + 2 * pixel.punto
        height: pixel.height + 2 * pixel.punto
        onCambiosChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            const p = pixel.punto, f = pixel.filas;
            const lleno = (x, y) => pixel.paleta[f[y]?.[x]] !== undefined;
            c.reset();
            for (let y = -1; y <= f.length; y++) {
                for (let x = -1; x <= f[0].length; x++) {
                    let tono = pixel.paleta[f[y]?.[x]];
                    if (!tono && pixel.borde && (lleno(x - 1, y) || lleno(x + 1, y) || lleno(x, y - 1) || lleno(x, y + 1)))
                        tono = pixel.borde;
                    if (tono) {
                        c.fillStyle = tono;
                        c.fillRect((x + 1) * p, (y + 1) * p, p, p);
                    }
                }
            }
        }
    }
}
