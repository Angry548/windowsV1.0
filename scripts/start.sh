#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

bash "$ROOT_DIR/scripts/check.sh"
load_env

running="$(docker ps -q --filter name='^/windows-v1$' | wc -l)"
if (( running > 0)); then
  yellow "El contenedor Windows ya estaba iniciado."
else
  compose up -d
fi

docker inspect -f '{{.State.Status}}' windows-v1 >/dev/null 2>&1
green "Contenedor iniciado."
echo
echo "Visor web local: http://${WEB_HOST:-127.0.0.1}:${WEB_PORT:-8006}"
echo "Acceso privado remoto: use una VPN, una red privada o un túnel autorizado."
echo "Prueba en Codespaces: abra el puerto privado 8006 desde la vista de puertos de VS Code."
if [[ "${RDP_ENABLED:-N}" =~ ^[Yy1]$ ]]; then
  echo "RDP privado: ${RDP_HOST:-127.0.0.1}:${RDP_PORT:-3389}"
fi
echo "Nota: la instalación inicial puede tardar varios minutos y requiere descargar Windows."
