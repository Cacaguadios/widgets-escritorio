// Temperaturas, ventiladores, sistema y programas que más CPU usan.
import QtQuick

Tarjeta {
    id: panel

    titulo: "~/sistema $ sensores"

    function velocidad(b) {
        return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " KB/s";
    }

    Row {
        spacing: 20

        Medidor {
            nombre: "CPU"
            base: Comun.cPrimario
            temp: Comun.datos?.cpu.temp ?? null
            detalle: Comun.datos ? Math.round(Comun.datos.cpu.uso) + "% uso" : ""
        }
        Medidor {
            nombre: "GPU"
            base: Comun.cTerciario
            temp: Comun.datos?.gpu.temp ?? null
            detalle: {
                const g = Comun.datos?.gpu;
                if (!g)
                    return "";
                if (g.dormida)
                    return "en reposo";
                return (g.uso === null ? "--" : Math.round(g.uso)) + "% · " + (g.vatios === null ? "--" : Math.round(g.vatios)) + " W";
            }
        }
    }

    // Historial de los últimos 2 minutos, de 30 a 100 °C
    Canvas {
        id: grafica

        width: 300
        height: 54
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const linea = (h, tono) => {
                c.strokeStyle = tono;
                c.lineWidth = 2;
                c.beginPath();
                let trazo = false;
                h.forEach((t, i) => {
                    if (t === null) {
                        trazo = false;
                        return;
                    }
                    const x = (60 - h.length + i) * width / 59;
                    const y = height - 2 - Math.max(0, Math.min(1, (t - 30) / 70)) * (height - 4);
                    trazo ? c.lineTo(x, y) : c.moveTo(x, y);
                    trazo = true;
                });
                c.stroke();
            };
            linea(Comun.histGpu, Comun.cTerciario);
            linea(Comun.histCpu, Comun.cPrimario);
        }

        Connections {
            target: Comun

            function onHistGpuChanged() {
                grafica.requestPaint();
            }
        }
    }

    Column {
        spacing: 4

        Ventilador {
            girar: panel.alFrente
            nombre: "CPU"
            tono: Comun.cPrimario
            rpm: Comun.datos?.fan.cpu ?? null
        }
        Ventilador {
            girar: panel.alFrente
            nombre: "GPU"
            tono: Comun.cTerciario
            rpm: Comun.datos?.fan.gpu ?? null
        }
    }

    Column {
        spacing: 4

        Dato {
            clave: "modo"
            valor: Comun.modo
        }
        Dato {
            clave: "ram"
            valor: Comun.datos ? Comun.datos.ram.usada.toFixed(1) + " / " + Comun.datos.ram.total.toFixed(1) + " GB" : "--"
        }
        Dato {
            clave: "red"
            valor: Comun.datos ? "↓ " + panel.velocidad(Comun.datos.red.baja) + "  ↑ " + panel.velocidad(Comun.datos.red.sube) : "--"
        }
        Dato {
            clave: "disco /"
            valor: Comun.datos ? Math.round(Comun.datos.disco) + "%" : "--"
        }
    }

    // Solo al frente (Super+J): así, de fondo, el panel no tapa al piloto
    Rectangle {
        width: 300
        height: 1
        visible: panel.alFrente
        color: Comun.cPista
    }

    Column {
        visible: panel.alFrente
        spacing: 4

        Repeater {
            model: 5

            Dato {
                required property int index
                readonly property var p: Comun.datos?.procesos[index] ?? null

                clave: p?.nombre ?? "--"
                valor: p ? p.uso.toFixed(0) + "%" : ""
            }
        }
    }
}
