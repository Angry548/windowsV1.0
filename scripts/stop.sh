#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_docker
load_env
if docker ps -a --format '{{.Names}}' | grep -qx 'windows-v1'; then
  compose stop
  green "La máquina virtual se apagó de forma controlada."
else
  yellow "No existe el contenedor windows-v1."
fi
