SHELL := /bin/bash

.PHONY: up down logs ps reset rebuild db-export db-import

up:
	docker compose up --build -d

down:
	docker compose down

logs:
	docker compose logs -f --tail=200

ps:
	docker compose ps

reset:
	docker compose down -v

rebuild:
	docker compose build --no-cache

# Exportar base de dados para backups/coretech_YYYYMMDD_HHMMSS.sql
db-export:
	@mkdir -p backups
	@docker exec coretech-db mysqldump -uroot -proot CoreTech > backups/coretech_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "[OK] Exportação guardada em backups/"

# Importar base de dados. Uso: make db-import FILE=backups/ficheiro.sql
db-import:
	@test -n "$(FILE)" || (echo "Uso: make db-import FILE=backups/ficheiro.sql" && exit 1)
	@docker exec -i coretech-db mysql -uroot -proot CoreTech < $(FILE)
	@echo "[OK] Importação concluída."
