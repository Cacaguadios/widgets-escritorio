#!/usr/bin/env bash
# Activa la lectura de RPM para el widget. Solo lee; no controla los ventiladores.
#   sudo bash instalar-ventiladores.sh            prueba y, si la lectura cuadra, instala
#   sudo bash instalar-ventiladores.sh --quitar   lo desinstala
set -euo pipefail

((EUID == 0)) || { echo "Ejecútalo con sudo."; exit 1; }
AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROGRAMA=/usr/local/lib/ventiladores/ventiladores.py
SERVICIO=/etc/systemd/system/ventiladores.service

if [[ "${1:-}" == --quitar ]]; then
  systemctl disable --now ventiladores.service || true
  rm -f "$SERVICIO" "$PROGRAMA"
  rmdir /usr/local/lib/ventiladores 2>/dev/null || true
  systemctl daemon-reload
  echo "Desinstalado."
  exit 0
fi

modprobe ec_sys
if ! python3 -I "$AQUI/ventiladores.py" --probar; then
  modprobe -r ec_sys || true
  echo "La lectura no cuadra con esta placa. No se instaló nada."
  exit 1
fi

# Copia propiedad de root: un servicio root no debe ejecutar un archivo editable por el usuario
install -D -o root -g root -m 755 "$AQUI/ventiladores.py" "$PROGRAMA"
cat >"$SERVICIO" <<'EOF'
[Unit]
Description=RPM de los ventiladores para el widget (solo lectura)

[Service]
ExecStartPre=/usr/bin/modprobe ec_sys
ExecStart=/usr/bin/python3 -I /usr/local/lib/ventiladores/ventiladores.py
RuntimeDirectory=ventiladores
Restart=on-failure
RestartSec=10
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
PrivateNetwork=yes

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now ventiladores.service
sleep 3
echo "Listo. RPM (CPU GPU): $(cat /run/ventiladores/rpm)"
