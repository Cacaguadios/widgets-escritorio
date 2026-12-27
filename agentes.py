#!/usr/bin/env python3
"""Escribe una línea JSON cuando cambia el estado de Claude, Codex o Antigravity.

Estados: trabajando, espera (pide permiso o respuesta), libre, cerrado.
Dentro de herdr el estado es exacto. Fuera de herdr se deduce: hay un proceso
abierto y sus archivos de conversación cambiaron hace menos de RECIENTE segundos.
Solo mira fechas de archivos, nunca su contenido.
"""
import json
import os
import subprocess
import time
from pathlib import Path

CASA = Path.home()
RECIENTE = 15
HERDR = CASA / ".local/bin/herdr"
NOMBRES = {"claude": "claude", "codex": "codex", "agy": "antigravity", "antigravity": "antigravity"}
ESTADOS = {"working": "trabajando", "blocked": "espera"}
PRIORIDAD = ["trabajando", "espera", "libre", "cerrado"]
CARPETAS = {
    "claude": [CASA / ".claude/projects"],
    "codex": [CASA / ".codex/sessions"],
    "antigravity": [CASA / f".gemini/{a}/{b}" for a in ("antigravity", "antigravity-ide")
                    for b in ("conversations", "brain")],
}


def de_herdr():
    try:
        r = subprocess.run([HERDR, "agent", "list"], capture_output=True, text=True, timeout=3)
        return json.loads(r.stdout)["result"]["agents"]
    except (OSError, ValueError, KeyError, subprocess.TimeoutExpired):
        return []


def procesos():
    n = dict.fromkeys(CARPETAS, 0)
    for p in os.scandir("/proc"):
        if p.name.isdigit():
            try:
                with open(f"/proc/{p.name}/comm") as f:
                    comm = f.read().strip()
            except OSError:
                continue
            if comm in ("claude", "codex"):
                n[comm] += 1
            elif comm == "agy" or comm.startswith("antigravity"):
                n["antigravity"] += 1
    return n


def hay_actividad(carpetas):
    limite = time.time() - RECIENTE
    for c in carpetas:
        for raiz, _, archivos in os.walk(c):
            for a in archivos:
                try:
                    if os.stat(os.path.join(raiz, a)).st_mtime > limite:
                        return True
                except OSError:
                    pass
    return False


def main():
    desde, anterior = {}, None
    while True:
        agentes, abiertos, ahora = de_herdr(), procesos(), {}
        for ia, carpetas in CARPETAS.items():
            propios = [a for a in agentes if NOMBRES.get(a.get("agent")) == ia]
            vistos = [(ESTADOS.get(a.get("agent_status"), "libre"), a.get("terminal_title_stripped") or "")
                      for a in propios]
            if abiertos[ia] > len(propios):
                # Con otro ya activo en herdr no hace falta mirar los archivos
                activo = not any(e == "trabajando" for e, _ in vistos) and not propios and hay_actividad(carpetas)
                vistos.append(("trabajando" if activo else "libre", ""))
            estado, tarea = min(vistos, key=lambda v: PRIORIDAD.index(v[0]), default=("cerrado", ""))
            if desde.get(ia, (None,))[0] != estado:
                desde[ia] = (estado, int(time.time()))
            ahora[ia] = {"estado": estado, "tarea": tarea, "desde": desde[ia][1]}
        if ahora != anterior:
            print(json.dumps(ahora, ensure_ascii=False), flush=True)
            anterior = ahora
        time.sleep(2)


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
