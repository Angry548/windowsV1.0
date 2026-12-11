.PHONY: help setup check start stop restart status logs backup restore

help:
	@echo "Comandos disponibles:"
	@echo "  make setup     - Crear o completar la configuracion local"
	@echo "  make check     - Comprobar Docker, recursos, KVM y configuracion"
	@echo "  make start     - Iniciar Windows o reutilizarlo si ya esta activo"
	@echo "  make stop      - Apagar Windows de forma controlada"
	@echo "  make restart   - Reiniciar Windows"
	@echo "  make status    - Mostrar el estado del contenedor"
	@echo "  make logs      - Mostrar los registros"
	@echo "  make backup    - Crear un respaldo con Windows apagado"
	@echo "  make restore   - Restaurar ARCHIVE=/ruta/respaldo.tar.gz"

setup:
	bash scripts/setup.sh

check:
	bash scripts/check.sh

start:
	bash scripts/start.sh

stop:
	bash scripts/stop.sh

restart:
	bash scripts/restart.sh

status:
	bash scripts/status.sh

logs:
	bash scripts/logs.sh

backup:
	FORCE="$(FORCE)" bash scripts/backup.sh

restore:
	FORCE="$(FORCE)" bash scripts/restore.sh "$(ARCHIVE)"
