#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_docker
load_env
if ! docker ps -a --format '{{.Names}}' | grep -qx 'windows-v1'; then
  yellow "Estado: no creado"
  exit 0
fi

docker inspect -f 'Estado: {{.State.Status}}
Inicio: {{.State.StartedAt}}
Reinicio: {{.RestartCount}}' windows-v1
compose ps
if docker ps --format '{{.Names}}' | grep -qx 'windows-v1'; then
  echo "Acceso: http://${WEB_HOST:-127.0.0.1}:${WEB_PORT:-8006}"
fi
