# Solución de problemas

## Docker no tiene permisos

Inicie Docker y asegúrese de que el usuario tenga acceso autorizado al proveedor de contenedores. No eleve privilegios salvo que sea necesario.

## KVM no está disponible

Ejecute `make check`. Si aparece una advertencia de KVM, puede usar emulación, pero el rendimiento será inferior. No pruebe a desactivar restricciones de Codespaces o del proveedor.

## El puerto 8006 no abre

Compruebe `make status`, `make logs` y que el navegador acceda a `127.0.0.1:8006` desde el mismo host. En Codespaces use el reenvío privado de VS Code.

## Windows no inicia

Revise `make logs`, confirme RAM y disco disponibles y quite dispositivos USB pasados manualmente. No elimine `windows/`.

## Restaurar un respaldo

```bash
make stop
make restore ARCHIVE=/ruta/respaldo.tar.gz
make start
```
