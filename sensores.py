#!/usr/bin/env python3
"""Lee los sensores y escribe una línea JSON cada INTERVALO segundos.

Los RPM vienen de /run/ventiladores/rpm, que escribe el servicio
ventiladores.service (ver instalar-ventiladores.sh). Un dato que no se puede
leer sale como null: nunca se inventa un valor.
"""
import json
import os
import subprocess
import time
from pathlib import Path

INTERVALO = 2
RPM = Path("/run/ventiladores/rpm")
TICKS = os.sysconf("SC_CLK_TCK")
RPM_CADUCA = 10  # segundos: si el servicio se detiene, no mostrar un valor viejo


def leer(ruta):
    try:
        return Path(ruta).read_text().strip()
    except OSError:
        return None


def buscar_coretemp():
    # El número de hwmon cambia entre arranques: se busca por nombre
    for h in Path("/sys/class/hwmon").glob("hwmon*"):
        if leer(h / "name") == "coretemp":
            for etiqueta in h.glob("temp*_label"):
                if (leer(etiqueta) or "").startswith("Package"):
                    return Path(str(etiqueta).replace("_label", "_input"))
    return None


def buscar_nvidia():
    for d in Path("/sys/bus/pci/devices").glob("*"):
        if leer(d / "vendor") == "0x10de" and (leer(d / "class") or "").startswith("0x03"):
            return d
    return None


def tiempos_cpu():
    v = [int(x) for x in Path("/proc/stat").read_text().split("\n", 1)[0].split()[1:9]]
    return sum(v), v[3] + v[4]


def numero(texto):
    try:
        return float(texto)
    except (TypeError, ValueError):
        return None


def leer_gpu(nvidia):
    vacio = {"temp": None, "uso": None, "vatios": None, "dormida": False}
    if nvidia is None:
        return vacio
    # Consultar una GPU suspendida la despertaría y gastaría batería
    if leer(nvidia / "power/runtime_status") == "suspended":
        return {**vacio, "dormida": True}
    try:
        r = subprocess.run(
            ["nvidia-smi", "--query-gpu=temperature.gpu,utilization.gpu,power.draw",
             "--format=csv,noheader,nounits"],
            capture_output=True, text=True, timeout=5)
    except (OSError, subprocess.TimeoutExpired):
        return vacio
    campos = [numero(c.strip()) for c in r.stdout.split("\n", 1)[0].split(",")]
    if r.returncode or len(campos) != 3:
        return vacio
    return {"temp": campos[0], "uso": campos[1], "vatios": campos[2], "dormida": False}


def leer_ventiladores():
    try:
        if time.time() - RPM.stat().st_mtime > RPM_CADUCA:
            return None, None
        cpu, gpu = RPM.read_text().split()
        return int(cpu), int(gpu)
    except (OSError, ValueError):
        return None, None


def leer_ram():
    m = {}
    for linea in Path("/proc/meminfo").read_text().splitlines():
        clave, valor = linea.split(":")
        m[clave] = int(valor.split()[0])
    return (m["MemTotal"] - m["MemAvailable"]) / 1048576, m["MemTotal"] / 1048576


def leer_red():
    """Bytes recibidos y enviados por las interfaces físicas."""
    rx = tx = 0
    for linea in Path("/proc/net/dev").read_text().splitlines()[2:]:
        nombre, datos = linea.split(":", 1)
        if Path(f"/sys/class/net/{nombre.strip()}/device").exists():
            v = datos.split()
            rx, tx = rx + int(v[0]), tx + int(v[8])
    return rx, tx


def leer_procesos():
    """Segundos de CPU acumulados por programa (suma sus procesos)."""
    usos = {}
    for p in os.scandir("/proc"):
        if p.name.isdigit():
            try:
                with open(f"/proc/{p.name}/stat") as f:
                    t = f.read()
            except OSError:
                continue
            campos = t[t.rindex(")") + 2:].split()
            usos[int(p.name)] = (t[t.index("(") + 1:t.rindex(")")], (int(campos[11]) + int(campos[12])) / TICKS)
    return usos


def mas_activos(antes, ahora, segundos):
    suma = {}
    for pid, (nombre, cpu) in ahora.items():
        if pid in antes:
            suma[nombre] = suma.get(nombre, 0) + cpu - antes[pid][1]
    orden = sorted(suma.items(), key=lambda x: -x[1])[:5]
    return [{"nombre": n, "uso": 100 * c / segundos} for n, c in orden]


def main():
    coretemp, nvidia = buscar_coretemp(), buscar_nvidia()
    total, ocioso = tiempos_cpu()
    red, procs, reloj = leer_red(), leer_procesos(), time.monotonic()
    time.sleep(0.5)
    while True:
        total2, ocioso2 = tiempos_cpu()
        uso = 100 * (1 - (ocioso2 - ocioso) / max(1, total2 - total))
        total, ocioso = total2, ocioso2
        crudo = numero(leer(coretemp)) if coretemp else None
        fan_cpu, fan_gpu = leer_ventiladores()
        ram, ram_total = leer_ram()
        disco = os.statvfs("/")
        red2, procs2, reloj2 = leer_red(), leer_procesos(), time.monotonic()
        lapso = reloj2 - reloj
        bajada, subida = ((b - a) / lapso for a, b in zip(red, red2))
        activos = mas_activos(procs, procs2, lapso)
        red, procs, reloj = red2, procs2, reloj2
        print(json.dumps({
            "cpu": {"temp": crudo / 1000 if crudo is not None else None, "uso": uso},
            "gpu": leer_gpu(nvidia),
            "fan": {"cpu": fan_cpu, "gpu": fan_gpu},
            "ram": {"usada": ram, "total": ram_total},
            "red": {"baja": bajada, "sube": subida},
            "procesos": activos,
            "disco": 100 * (1 - disco.f_bavail / disco.f_blocks),
            "encendido": int(float(Path("/proc/uptime").read_text().split()[0])),
        }), flush=True)
        time.sleep(INTERVALO)


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
