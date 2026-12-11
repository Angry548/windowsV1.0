# Instalación

## 1. Preparar el servidor

Instale Docker Engine y Docker Compose en un sistema Linux autorizado. Habilite virtualización VT-x/AMD-V en el firmware y KVM anidado si el servidor es una máquina virtual.

```bash
git clone https://github.com/Angry548/windowsV1.0.git
cd windowsV1.0
make setup
make check
```

## 2. Revisar recursos

El perfil equilibrado usa 4 CPU, 8 GiB de RAM y 64 GB de disco. Reserve recursos para Linux.

## 3. Iniciar

```bash
make start
make logs
```

Espere la descarga e instalación inicial. Abra `http://127.0.0.1:8006` únicamente desde el mismo servidor o desde una URL de reenvío privado.

## 4. Detener y respaldar

```bash
make stop
make backup
make start
```
