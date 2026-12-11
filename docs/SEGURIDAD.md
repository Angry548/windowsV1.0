# Seguridad

- El visor web usa localhost por defecto.
- RDP usa localhost por defecto y se activa explícitamente.
- `.env` no debe compartirse ni subirse a Git.
- Las credenciales se generan en `make setup` y pueden rotarse cambiando `.env`.
- No use contraseñas conocidas o predeterminadas.
- Proteja el acceso remoto con VPN, túnel autenticado o proxy con TLS.
- Mantenga Windows Defender, firewall y actualizaciones habilitados.
- Cree respaldos con Windows apagado y guárdelos cifrados si contienen datos personales.
- Nunca coloque ISO, discos virtuales, respaldos, documentos personales o tokens en Git.
