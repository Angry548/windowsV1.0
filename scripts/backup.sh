#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_docker
load_env
mkdir -p "$ROOT_DIR/backups"

if [[ "${FORCE:-0}" != "1" ]]; then
  read -r -p "Se apagará Windows y se creará un respaldo completo. ¿Continuar? [s/N] " answer
  [[ "$answer" =~ ^[sS]$ ]] || { yellow "Copia cancelada."; exit 0; }
fi

if docker ps -a --format '{{.Names}}' | grep -qx 'windows-v1'; then
  compose stop
fi

timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
archive="$ROOT_DIR/backups/windows-$timestamp.tar.gz"
partial="$archive.part"
trap 'rm -f -- "$partial"' EXIT
tar -C "$ROOT_DIR" -czf "$partial" windows
mv "$partial" "$archive"
trap - EXIT
chmod 600 "$archive"
green "Respaldo creado: $archive"
