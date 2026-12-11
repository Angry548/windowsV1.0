#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

load_env
failures=0
warnings=0

require_docker || exit 1

mem_kb=$(awk '/MemTotal/{print $2}' /proc/meminfo)
mem_gb=$((mem_kb / 1024 / 1024))
cpus=$(nproc)
disk_gb=$(df -P "$ROOT_DIR" | awk 'NR==2 {printf "%d", $4/1024/1024}')

green "Entorno: $(uname -m), ${cpus} CPU(s), ${mem_gb} GiB RAM, ${disk_gb} GiB libres."
disk="${DISK_SIZE:-64G}"
disk_number="${disk//[^0-9]/}"
disk_gib=64
if [[ "$disk" =~ ^[0-9]+G$ && "$disk_number" =~ ^[0-9]+$ ]]; then disk_gib="$disk_number"; fi
if [[ "$disk" =~ ^[0-9]+T$ && "$disk_number" =~ ^[0-9]+$ ]]; then disk_gib=$((disk_number * 1024)); fi
required_gib=$((32 + disk_gib))

if (( disk_gb < required_gib)); then
  red "Espacio insuficiente: se requieren al menos ${required_gib} GiB libres (32 GiB para instalación + ${disk_gib} GiB para el disco virtual)."
  ((failures+=1))
elif (( disk_gb < required_gib + 16)); then
  yellow "Espacio ajustado: quedan menos de $((required_gib + 16)) GiB libres; se recomienda reservar 16 GiB adicionales para crecimiento y respaldos."
  ((warnings+=1))
fi

if [[ -n "${CPU_CORES:-}" ]] && [[ "$CPU_CORES" =~ ^[0-9]+$ ]] && (( CPU_CORES > cpus )); then
  red "CPU_CORES=$CPU_CORES supera las $cpus CPU visibles."
  ((failures+=1))
fi

ram="${RAM_SIZE:-8G}"
ram_number="${ram//[^0-9]/}"
if [[ "$ram" == *G && "$ram_number" =~ ^[0-9]+$ ]] && (( ram_number > mem_gb - 1)); then
  red "RAM_SIZE=$ram es demasiado alta para reservar memoria al anfitrión."
  ((failures+=1))
fi

if [[ -c /dev/kvm ]] && docker run --rm --device=/dev/kvm:/dev/kvm debian:12-slim true >/dev/null 2>&1; then
  green "KVM disponible y accesible desde Docker."
else
  yellow "KVM no disponible o no accesible: Windows usará emulación más lenta."
  ((warnings+=1))
fi

if [[ -c /dev/net/tun ]]; then green "/dev/net/tun disponible."; else yellow "/dev/net/tun no disponible."; ((warnings+=1)); fi

if [[ -n "${WINDOWS_PASSWORD:-}" ]] && [[ "${WINDOWS_PASSWORD}" == "CAMBIE_ESTA_CLAVE" || ${#WINDOWS_PASSWORD} -lt 12 ]]; then
  red "WINDOWS_PASSWORD no es segura o sigue usando el valor de ejemplo."
  ((failures+=1))
elif [[ -z "${WINDOWS_PASSWORD:-}" ]]; then
  red "Falta WINDOWS_PASSWORD en .env."
  ((failures+=1))
else
  green "Credenciales locales configuradas."
fi

if [[ -f "$ENV_FILE" ]] && [[ $(stat -c '%a' "$ENV_FILE") != "600" ]]; then
  yellow ".env debería tener permisos 0600."
  chmod 600 "$ENV_FILE"
fi

if ! compose config >/dev/null 2>&1; then
  red "La configuración de Docker Compose no es válida."
  ((failures+=1))
else
  green "Docker Compose válido."
fi

if (( failures > 0)); then
  red "Comprobación terminada con $failures error(es) y $warnings advertencia(s)."
  exit 1
fi
yellow "Comprobación terminada con $warnings advertencia(s), sin errores bloqueantes."
