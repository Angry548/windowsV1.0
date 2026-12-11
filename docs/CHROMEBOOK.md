# Acceso desde una Chromebook

## Recomendación

Para uso cotidiano se recomienda Chrome Remote Desktop sobre un equipo Windows existente. Es más sencillo que administrar Docker y no expone puertos web.

## Chromebook a Windows existente

1. Configure Chrome Remote Desktop en el equipo Windows.
2. Cree una cuenta separada.
3. Mantenga Windows actualizado y protegido.
4. Abra Chrome en la Chromebook y use el acceso autorizado.
5. Active el modo de pantalla completa.

## Chromebook a Windows virtual

La URL privada debe terminar en un acceso protegido por VPN o proxy autenticado. No exponga `8006` ni `3389` a Internet público.

El visor web permite teclado y ratón. RDP puede ofrecer menos latencia y transferencia de archivos, pero solo debe utilizarse dentro de una red privada.

## Acceder al repositorio desde Chrome

1. Inicie sesión en GitHub desde Chrome.
2. Abra `https://github.com/Angry548/windowsV1.0`.
3. Puede leer la documentación sin instalar software adicional.
4. Para modificar o probar el proyecto, use el botón `Code` y abra el repositorio en Codespaces.

## Abrir un Codespace de prueba

1. En GitHub, abra `Angry548/windowsV1.0`.
2. Seleccione `Code` → `Codespaces` → `Create codespace on main`.
3. Espere a que VS Code Web termine de crear el entorno.
4. Codespaces crea `.env` automáticamente, genera una contraseña aleatoria y prepara Docker sin iniciar Windows.
5. Ejecute:

```bash
make setup
make check
make help
```

La comprobación muestra errores reales si faltan RAM, CPU o almacenamiento. No cambie de máquina ni aumente recursos sin autorización.

## Abrir el visor gráfico durante una prueba autorizada

El proyecto reenvía el puerto `8006` como privado y descriptivo. Después de iniciar el contenedor:

```bash
make start
make status
make logs
```

1. Abra la pestaña `Ports` o `Puertos` de VS Code.
2. Busque `WindowsV1.0 - visor gráfico privado`.
3. Abra el puerto con visibilidad `Private`.
4. Complete el visor protegido con las credenciales locales configuradas.

No cambie el puerto a `Public` ni publique `3389`.

## Uso diario en un servidor propio compatible

1. Instale Linux, Docker Engine y Docker Compose en el servidor.
2. Clone el repositorio y entre en el directorio.
3. Ejecute una sola vez `make setup` y luego `make check`.
4. Ejecute `make start`.
5. Desde la Chromebook, acceda a través de una VPN privada o proxy autenticado.
6. En el navegador abra la URL privada proporcionada por el administrador.
7. Utilice el modo de pantalla completa disponible en Chrome.

No abra directamente el puerto 8006 a Internet. Para RDP use una VPN y mantenga RDP limitado a localhost.

## Apagar Windows

Use siempre el comando del servidor:

```bash
make stop
```

Para reiniciar:

```bash
make restart
```

También puede apagar Windows desde el menú de inicio, pero `make stop` aplica apagado controlado a nivel del contenedor.

## Archivos y programas

- Guarde documentos en `Shared` o en una ubicación respaldada.
- `make stop` conserva el disco persistente de `windows/`.
- `make backup` crea una copia después de apagar Windows.
- Los programas instalados y los documentos permanecen mientras no se elimine `windows/` ni se restaure otro disco.
- Nunca suba discos virtuales, respaldos o documentos personales a GitHub.

## Resolver problemas de conexión

- Si no abre el visor: `make status` y `make logs`.
- Si usa Codespaces: confirme que el puerto 8006 esté marcado como privado.
- Si usa el servidor propio: confirme la VPN y que el navegador esté autorizado.
- Si el visor deja de responder: ejecute `make restart` desde el servidor.
- Si Windows tarda en aparecer: espere a la instalación inicial y revise `make logs`.
- Si falta KVM: lea la advertencia de `make check`; el rendimiento puede ser inferior.
