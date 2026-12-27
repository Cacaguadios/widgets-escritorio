// Una mascota por cada IA que trabaja. Con dos o más, juegan a la pelota.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: ventana

    readonly property var ias: ["claude", "codex", "antigravity"]
    property int reloj: 0
    property int presentes: 0

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "widgets-mascotas"
    WlrLayershell.layer: WlrLayer.Top // un juego en pantalla completa las tapa
    implicitWidth: 520
    implicitHeight: 190
    visible: presentes > 0
    mask: Region {}

    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: 12
        right: 40
    }

    Repeater {
        id: grupo

        model: ventana.ias

        Mascota {
            id: bicho

            required property string modelData
            required property int index
            readonly property string estado: Comun.mascotas[modelData] ? Comun.estadoDe(modelData) : "cerrado"
            readonly property bool trabaja: estado === "trabajando"
            property bool trabajaba: false
            property int fiesta: 0 // cuadros que quedan de celebración
            property bool presente: false
            property int destino: 0

            ia: modelData
            x: 20 + index * 200
            y: ventana.height - height
            visible: presente

            onPresenteChanged: ventana.presentes += presente ? 1 : -1
            Component.onCompleted: revisar()
            onEstadoChanged: revisar()

            function revisar() {
                // Aquí "trabaja" puede traer aún el valor anterior: usar "estado"
                if (estado === "trabajando" || estado === "espera") {
                    trabajaba = true;
                    presente = true;
                    fiesta = 0;
                } else if (trabajaba) {
                    trabajaba = false;
                    fiesta = 50;
                }
            }
        }
    }

    // ── Pelota ───────────────────────────────────────────
    Rectangle {
        id: pelota

        property int de: 0
        property int a: 1
        property real avance: 0

        visible: false
        width: 16
        height: 16
        radius: 8
        color: "#ffd166"
        border.width: 3
        border.color: "#d9822b"
    }

    function bichos() {
        return ias.map((_, i) => grupo.itemAt(i)).filter(b => b?.presente);
    }

    // 10 cuadros por segundo, y solo mientras hay alguna mascota
    Timer {
        running: ventana.visible
        interval: 100
        repeat: true
        onTriggered: ventana.cuadro()
    }

    function cuadro() {
        reloj++;
        const todos = bichos();
        const ancho = width - 80;
        const jugadores = todos.filter(b => b.trabaja);
        let listos = true;

        todos.forEach((b, i) => {
            // Lugar de cada quien: sola pasea, acompañada se reparte el espacio
            if (todos.length > 1)
                b.destino = Math.round(20 + i * (ancho - 40) / (todos.length - 1));
            else if (b.trabaja && Math.abs(b.x - b.destino) < 6)
                b.destino = b.x < ancho / 2 ? ancho - 10 : 10;

            const falta = b.destino - b.x;
            const anda = Math.abs(falta) > 6 && b.fiesta === 0 && b.estado !== "espera";
            if (anda) {
                b.x += Math.sign(falta) * (todos.length > 1 ? 12 : 5);
                b.izquierda = falta < 0;
                if (b.trabaja)
                    listos = false;
            }
            const vuela = b.ia === "antigravity";
            if (anda || vuela ? reloj % 2 === 0 : b.trabaja && reloj % 5 === 0)
                b.paso++;
            b.salto = vuela ? 8 + Math.round(4 * Math.sin(reloj / 5)) : 0;

            if (b.estado === "espera") {
                b.globo = "¡te toca!";
            } else if (b.fiesta > 0) {
                b.globo = "¡listo!";
                b.salto += Math.abs(Math.round(22 * Math.sin(reloj / 2.5)));
                if (--b.fiesta === 0)
                    b.presente = false;
            } else {
                b.globo = b.trabaja && todos.length === 1 ? ".".repeat(1 + Math.floor(reloj / 4) % 3) : "";
            }
        });

        // Pases entre las que trabajan, en ronda
        if (jugadores.length < 2 || !listos) {
            pelota.visible = false;
            pelota.avance = 0;
            pelota.de = 0;
            pelota.a = 1;
            return;
        }
        const de = jugadores[pelota.de % jugadores.length];
        const a = jugadores[pelota.a % jugadores.length];
        const t = pelota.avance;
        pelota.visible = true;
        pelota.x = de.x + (a.x - de.x) * t + 32;
        pelota.y = height - 62 - 4 * 85 * t * (1 - t);
        de.izquierda = a.x < de.x;
        a.izquierda = de.x < a.x;
        if (t > 0.7)
            a.salto += 14;
        if (t < 0.2)
            de.salto += 6;
        pelota.avance += 0.09;
        if (pelota.avance >= 1) {
            pelota.avance = 0;
            pelota.de = pelota.a % jugadores.length;
            pelota.a = (pelota.de + 1) % jugadores.length;
        }
    }
}
