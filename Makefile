.DEFAULT_GOAL := help
COMPOSE := docker compose

.PHONY: help setup up down restart logs ps destroy

help: ## Muestra los comandos disponibles
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

setup: ## Crea .env a partir de .env.example si no existe
	@test -f .env || (cp .env.example .env && echo ".env creado: revisa la contraseña")

up: setup ## Levanta Odoo y PostgreSQL en segundo plano
	$(COMPOSE) up -d

down: ## Detiene los contenedores (conserva los datos)
	$(COMPOSE) down

restart: ## Reinicia solo Odoo (útil tras cambiar config o módulos)
	$(COMPOSE) restart odoo

logs: ## Sigue los logs de Odoo
	$(COMPOSE) logs -f odoo

ps: ## Estado de los contenedores
	$(COMPOSE) ps

destroy: ## BORRA contenedores y volúmenes (base de datos incluida)
	@read -p "Esto elimina TODOS los datos. ¿Continuar? [s/N] " ans && [ "$$ans" = "s" ]
	$(COMPOSE) down -v
