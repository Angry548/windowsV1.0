#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_docker

if [[ ! -f "$ENV_FILE" ]]; then
  cp "$ENV_EXAMPLE" "$ENV_FILE"
  chmod 600 "$ENV_FILE"
  password="$(openssl rand -base64 24 | tr -d '=+/' | cut -c1-24)"
  sed -i "s/^WINDOWS_PASSWORD=.*/WINDOWS_PASSWORD=$password/" "$ENV_FILE"
  sed -i "s/CAMBIE_ESTA_CLAVE/$password/g" "$ENV_FILE"

  cpus="$(nproc)"
  mem_kb="$(awk '/MemTotal/{print $2}' /proc/meminfo)"
  mem_gb="$((mem_kb / 1024 / 1024))"
  if (( cpus < 4 || mem_gb < 8)); then
    sed -i 's/^CPU_PROFILE=.*/CPU_PROFILE=basic/' "$ENV_FILE"
    sed -i 's/^CPU_CORES=.*/CPU_CORES=2/' "$ENV_FILE"
    sed -i 's/^RAM_SIZE=.*/RAM_SIZE=4G/' "$ENV_FILE"
    yellow "Recursos limitados detectados: se aplicó el perfil básico (2 CPU, 4 GiB)."
  fi
  green "Se creó .env con credenciales aleatorias protegidas por permisos 0600."
else
  chmod 600 "$ENV_FILE"
  yellow "Se conservó la configuración existente de .env."
fi

load_env
mkdir -p "$ROOT_DIR/windows" "$ROOT_DIR/backups"
chmod 700 "$ROOT_DIR/windows" "$ROOT_DIR/backups"

cat > "$OVERRIDE_FILE" <<'EOF'
services:
  windows:
EOF

devices=()
if [[ -c /dev/kvm ]]; then devices+=("      - /dev/kvm"); fi
if [[ -c /dev/net/tun ]]; then devices+=("      - /dev/net/tun"); fi
if (( ${#devices[@]} > 0)); then
  printf '    devices:\n' >> "$OVERRIDE_FILE"
  printf '%s\n' "${devices[@]}" >> "$OVERRIDE_FILE"
fi
if [[ ! -c /dev/kvm ]]; then
  cat >> "$OVERRIDE_FILE" <<'EOF'
    environment:
      KVM: "N"
EOF
  sed -i 's/^KVM=.*/KVM=N/' "$ENV_FILE"
fi

if [[ "${RDP_ENABLED:-N}" =~ ^[Yy1]$ ]]; then
  cat >> "$OVERRIDE_FILE" <<EOF
    ports:
      - "\${RDP_HOST:-127.0.0.1}:\${RDP_PORT:-3389}:3389/tcp"
      - "\${RDP_HOST:-127.0.0.1}:\${RDP_PORT:-3389}:3389/udp"
EOF
fi

green "Se prepararon directorios y el override de Docker Compose."
echo
bash "$ROOT_DIR/scripts/check.sh"
