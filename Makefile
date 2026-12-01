.DEFAULT_GOAL := help
-include .env

COMPOSE := docker compose
EXEC    := $(COMPOSE) exec odoo odoo

# Apps de la demo: Ventas, Compras, Inventario y Facturación
MODULES      := sale_management purchase stock account
ODOO_LANG    := es_419
# País de la empresa: al instalar `account` Odoo instala su localización (l10n_pe)
ODOO_COUNTRY := PE
# Datos de la demo (se instalan después, cuando la localización ya cargó impuestos y cuentas)
DEMO_MODULES := demo_cvi_data

.PHONY: help setup up down restart logs ps init-db upgrade-demo reset-db destroy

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

init-db: ## Crea la base de la demo e instala las apps
	$(EXEC) db init $(ODOO_DB) $(INIT_FLAGS) --language $(ODOO_LANG) --country $(ODOO_COUNTRY) --password $(ODOO_ADMIN_PASSWORD)
	$(EXEC) module install -d $(ODOO_DB) $(MODULES)
	$(EXEC) module install -d $(ODOO_DB) $(DEMO_MODULES)
	$(COMPOSE) restart odoo

upgrade-demo: ## Aplica cambios del módulo de datos de la demo
	$(EXEC) module upgrade -d $(ODOO_DB) $(DEMO_MODULES)
	$(COMPOSE) restart odoo

reset-db: ## BORRA la base de la demo y la vuelve a crear desde cero
	@read -p "Esto elimina la base '$(ODOO_DB)'. ¿Continuar? [s/N] " ans && [ "$$ans" = "s" ]
	$(MAKE) init-db INIT_FLAGS=--force

destroy: ## BORRA contenedores y volúmenes (base de datos incluida)
	@read -p "Esto elimina TODOS los datos. ¿Continuar? [s/N] " ans && [ "$$ans" = "s" ]
	$(COMPOSE) down -v
