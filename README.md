# WindowsV1.0

Versión inicial pública: `0.1.0-alpha`

WindowsV1.0 ejecuta una máquina Windows 11 real dentro de una máquina virtual QEMU/KVM gestionada por Docker Compose. Permite acceder al escritorio desde Google Chrome sin instalar Windows en la Chromebook.

> El contenedor sirve Windows con componentes oficiales de Dockur. Este proyecto no distribuye Windows ni claves de activación. Se requiere una licencia válida.

## Características

- Windows 11 Pro español por defecto; otras versiones pueden configurarse con `WINDOWS_VERSION`.
- 4 núcleos y 8 GiB de RAM por defecto; perfiles básico, equilibrado y avanzado.
- Disco virtual persistente de 64 GB; soporte configurable para discos mayores.
- Visualizador web en `127.0.0.1:8006` y RDP opcional limitado a localhost.
- Aceleración KVM cuando existe y descarga automática a QEMU sin aceleración cuando no existe.
- Credenciales locales aleatorias generadas por `make setup`.
- Respaldos y restauraciones con confirmación explícita.
- GitHub Codespaces se usa para desarrollo y validación, no como servidor público de escritorio.

## Arquitectura

```mermaid
flowchart LR
  C[Chromebook / navegador Chrome] -->|VPN o túnel autorizado| P[Proxy seguro privado]
  P -->|localhost| D[Docker Compose]
  D --> W[dockur/windows:6.06]
  W --> Q[QEMU/KVM]
  Q --> G[Windows 11 real]
  D --> V[windows/ disco persistente]
  D --> S[Shared / transferencia de archivos]
```

El visor web usa noVNC. RDP, VPN o un túnel privado pueden mejorar la experiencia. Los puertos 8006 y 3389 no deben publicarse directamente a Internet.

## Tecnologías

- Docker Engine y Docker Compose
- Imagen oficial `dockurr/windows`
- QEMU/KVM
- Bash y Make
- GitHub Codespaces
- GitHub Actions

## Requisitos

### Servidor recomendado

- Linux x86-64 con Docker y KVM.
- CPU con virtualización habilitada.
- 8 GiB de RAM libres como mínimo; 16 GiB recomendados.
- 64 GB libres como mínimo; 128 GB recomendados.
- Linux con `/dev/kvm` y, si se necesita NAT avanzado, `/dev/net/tun`.

| Perfil | Núcleos | RAM | Disco |
|---|---:|---:|---:|
| Básico | 2 | 4 GB | 64 GB |
| Equilibrado | 4 | 8 GB | 64 GB |
| Avanzado | 8 | 16 GB | 128 GB |

## Instalación rápida

```bash
git clone https://github.com/Angry548/windowsV1.0.git
cd windowsV1.0
make setup
make check
make start
```

Abra `http://127.0.0.1:8006` en el equipo donde se ejecuta Docker. Desde Codespaces use el reenvío privado de VS Code si está permitido; no abra puertos al público.

## Comandos

| Comando | Acción |
|---|---|
| `make setup` | Crea `.env`, credenciales, directorios y el override local. |
| `make check` | Valida Docker, Compose, recursos, KVM y seguridad básica. |
| `make start` | Inicia o reutiliza el contenedor e informa el acceso. |
| `make stop` | Apaga Windows de forma controlada. |
| `make restart` | Detiene e inicia de nuevo. |
| `make status` | Muestra el estado del contenedor. |
| `make logs` | Sigue los registros de instalación y arranque. |
| `make backup` | Detiene Windows y comprime `windows/` en `backups/`. |
| `make restore ARCHIVE=/ruta/respaldo.tar.gz` | Restaura un respaldo después de confirmar. |
| `make help` | Lista todas las opciones disponibles en español. |

## Configuración

Edite `.env`, que se excluye de Git:

```dotenv
WINDOWS_VERSION=11
WINDOWS_LANGUAGE=Spanish
WINDOWS_KEYBOARD=es-ES
WINDOWS_REGION=es-ES
CPU_CORES=4
RAM_SIZE=8G
DISK_SIZE=64G
AUDIO=Y
RDP_ENABLED=N
```

La licencia y activación deben gestionarse mediante una licencia válida. No desactive Windows Defender, el firewall ni las actualizaciones.

## Acceso desde Chromebook

### Opción recomendada: equipo Windows existente

Chrome Remote Desktop suele ser la opción más sencilla:

1. Instale Chrome Remote Desktop en el equipo Windows autorizado.
2. Configure una cuenta independiente.
3. Active el acceso PIN.
4. En la Chromebook, abra Chrome Remote Desktop y use el acceso autorizado.
5. Use pantalla completa desde Chrome.

### Opción Docker

1. Prepare el servidor con `make setup`, `make check` y `make start`.
2. Conecte la Chromebook mediante una VPN privada o túnel autorizado.
3. Abra únicamente la URL privada proporcionada por el administrador.
4. Para mejor respuesta, use RDP dentro de la VPN.

Para compartir el acceso con un familiar, use una VPN o red privada administrada, cuentas independientes y no envíe contraseñas por enlaces públicos.

## Persistencia y respaldos

- `windows/` contiene el disco y datos persistentes.
- Guarde documentos en `Shared` o en almacenamiento respaldado.
- Haga copias con Windows apagado: `make backup`.
- Para restaurar: `make stop`, `make restore ARCHIVE=/ruta/respaldo.tar.gz`, y `make start`.
- Nunca suba discos, ISO, respaldos, `.env` o documentos personales a GitHub.

## Seguridad

- `.env` tiene permisos `0600` y está excluido por Git.
- No use las credenciales predeterminadas.
- No publique los puertos `8006` o `3389` a Internet.
- Para acceso remoto use una VPN, una red privada administrada o un proxy con TLS y autenticación.
- Mantenga Windows Defender, firewall y actualizaciones habilitados.

## Actualización

La imagen está fijada en `dockurr/windows:6.06`. Para revisar una versión nueva:

```bash
make stop
make backup
docker pull dockurr/windows:6.06
# Cambie WINDOWS_IMAGE en .env solo después de revisar la versión.
make start
```

La imagen también puede fijarse por digest OCI.

## Solución de problemas

Véase [docs/SOLUCION_PROBLEMAS.md](docs/SOLUCION_PROBLEMAS.md).

## Compatibilidad con GitHub Codespaces

Este entorno es x86-64 y dispone de `/dev/kvm`, con acceso desde contenedores Docker. Aun así, Codespaces no garantiza virtualización ni recursos suficientes para ejecutar Windows:

- Docker y Compose sirven para desarrollo y validación.
- Descargar e instalar Windows consume red, CPU, RAM y disco.
- Codespaces no es un servidor permanente.
- El despliegue cotidiano debe ser un Linux físico o servidor compatible.

El puerto 8006 se reenvía como privado desde `.devcontainer/devcontainer.json`. Para cambiar el tipo de máquina:

1. Abra el menú de Codespaces en GitHub.
2. Seleccione el Codespace.
3. Use `Change machine type` y elija una mayor solo si necesita recursos y dispone de autorización presupuestaria.
4. Reinicie el Codespace si GitHub lo solicita.

No se recomienda ni se ejecuta automáticamente un cambio de máquina ni el arranque de Windows desde este proyecto.

## Licencias y costos

- QEMU, Docker Compose y Dockur tienen sus respectivas licencias.
- Windows requiere una licencia válida y uso conforme a los términos de Microsoft.
- Este proyecto no incluye Windows ni claves de activación.
- Codespaces puede consumir presupuesto o horas según el plan.
- Un servidor propio consume electricidad y puede necesitar almacenamiento adicional.
- Una VPN comercial o servidor remoto puede tener una cuota mensual; este proyecto no contrata ni configura esos gastos.

## Créditos

- [Dockur Windows](https://github.com/dockur/windows)
- [Docker](https://www.docker.com/)
- [QEMU](https://www.qemu.org/)
- [Chrome Remote Desktop](https://remotedesktop.google.com/)