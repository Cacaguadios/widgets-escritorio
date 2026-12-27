// Temperaturas, ventiladores y sistema.
import QtQuick

Tarjeta {
    id: panel

    titulo: "~/sistema $ sensores"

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
            clave: "disco /"
            valor: Comun.datos ? Math.round(Comun.datos.disco) + "%" : "--"
        }
        Dato {
            clave: "encendido"
            valor: {
                if (!Comun.datos)
                    return "--";
                const m = Math.floor(Comun.datos.encendido / 60);
                return Math.floor(m / 60) + " h " + (m % 60) + " min";
            }
        }
    }
}
