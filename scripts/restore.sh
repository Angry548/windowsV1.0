#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_docker
load_env

archive="${1:-${ARCHIVE:-}}"
if [[ -z "$archive" ]]; then
  echo "Uso: make restore ARCHIVE=/ruta/windows-...tar.gz"
  exit 2
fi
[[ -f "$archive" ]] || { red "No existe el respaldo indicado."; exit 1; }

archive="$(cd "$(dirname "$archive")" && pwd)/$(basename "$archive")"

if [[ "${FORCE:-0}" != "1" ]]; then
  read -r -p "Esta operación reemplazará windows/ con el respaldo seleccionado. ¿Continuar? [s/N] " answer
  [[ "$answer" =~ ^[sS]$ ]] || { yellow "Restauración cancelada."; exit 0; }
fi

if docker ps -a --format '{{.Names}}' | grep -qx 'windows-v1'; then compose stop; fi
temp="$(mktemp -d)"
trap 'rm -rf -- "$temp"' EXIT
tar -tzf "$archive" >/dev/null 2>&1 || { red "El archivo no es un respaldo tar.gz válido."; exit 1; }
while IFS= read -r entry; do
  if [[ "$entry" == /* || "$entry" == ../* || "$entry" == ../* ]]; then
    red "El respaldo contiene una ruta insegura y no será restaurado."
    exit 1
  fi
done < <(tar -tzf "$archive")
while IFS= read -r metadata; do
  type="${metadata:0:1}"
  if [[ "$type" == "l" || "$type" == "h" ]]; then
    red "El respaldo contiene enlaces y no será restaurado."
    exit 1
  fi
done < <(tar -tvzf "$archive")
tar -C "$temp" -xzf "$archive" --no-same-owner --no-same-permissions
[[ -d "$temp/windows" ]] || { red "El archivo no contiene una carpeta windows válida."; exit 1; }
mv "$ROOT_DIR/windows" "$temp/previous-windows"
if ! mv "$temp/windows" "$ROOT_DIR/windows"; then
  mv "$temp/previous-windows" "$ROOT_DIR/windows"
  red "No se pudo restaurar el respaldo. Se conservó la información anterior."
  exit 1
fi
chmod 700 "$ROOT_DIR/windows"
green "Respaldo restaurado. Ejecute make start."
