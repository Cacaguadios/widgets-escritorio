#!/usr/bin/env python3
"""Lee los RPM de los ventiladores del controlador embebido (EC). SOLO LECTURA.

La Gigabyte G5 usa una placa Clevo. En esas placas:
  0x07 temperatura CPU   0xD0-D1 ventilador CPU   0xD2-D3 ventilador GPU
  RPM = 2156220 / valor
Necesita root y el módulo ec_sys (se carga sin permiso de escritura).

  ventiladores.py --probar    muestra una lectura y comprueba que tenga sentido
  ventiladores.py             escribe /run/ventiladores/rpm cada 2 segundos
"""
import os
import sys
import time
from pathlib import Path

EC = "/sys/kernel/debug/ec/ec0/io"
SALIDA = Path("/run/ventiladores/rpm")
CONSTANTE = 2156220


def leer_ec():
    with open(EC, "rb", buffering=0) as f:
        def byte(pos):
            f.seek(pos)
            return f.read(1)[0]

        def rpm(pos):
            crudo = byte(pos) << 8 | byte(pos + 1)
            return CONSTANTE // crudo if crudo else 0

        return byte(0x07), rpm(0xD0), rpm(0xD2)


def temp_cpu():
    for h in Path("/sys/class/hwmon").glob("hwmon*"):
        if (h / "name").read_text().strip() == "coretemp":
            return int((h / "temp1_input").read_text()) / 1000
    return None


def probar():
    validas = 0
    for _ in range(5):
        ec, cpu, gpu = leer_ec()
        real = temp_cpu()
        print(f"CPU según EC: {ec} °C | según el kernel: {real} °C | "
              f"ventilador CPU: {cpu} RPM | ventilador GPU: {gpu} RPM")
        # La temperatura conocida confirma que el mapa del EC es el correcto
        cuadra = real is not None and abs(ec - real) <= 20
        if cuadra and all(r == 0 or 500 <= r <= 8000 for r in (cpu, gpu)) and cpu + gpu > 0:
            validas += 1
        time.sleep(1)
    print("Lecturas con sentido:", validas, "de 5")
    return validas >= 4


if __name__ == "__main__":
    if "--probar" in sys.argv:
        sys.exit(0 if probar() else 1)
    while True:
        _, cpu, gpu = leer_ec()
        temporal = SALIDA.with_suffix(".tmp")
        temporal.write_text(f"{cpu} {gpu}\n")
        os.chmod(temporal, 0o644)
        temporal.replace(SALIDA)
        time.sleep(2)
