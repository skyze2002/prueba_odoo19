.DEFAULT_GOAL := help
-include .env
# `make init-db ODOO_DB=otra` solo cambia la base de los comandos; el servidor
# sigue leyendo su filtro de .env (make exporta las variables de la línea de comandos)
unexport ODOO_DB

COMPOSE := docker compose
# Contenedor temporal para comandos de base de datos, con el servidor detenido:
# así sus tareas programadas no compiten con la instalación de módulos.
# --entrypoint evita que el script de la imagen agregue --db_host & cía. al final
# (rompería los subcomandos); la conexión se toma de las variables PG*.
RUN     := $(COMPOSE) run --rm --entrypoint odoo odoo

# Apps de la demo: Ventas, Compras, Inventario y Facturación
MODULES      := sale_management purchase stock account
ODOO_LANG    := es_419
# País de la empresa: al instalar `account` Odoo instala su localización (l10n_pe)
ODOO_COUNTRY := PE
# Datos de la demo (se instalan después, cuando la localización ya cargó impuestos y cuentas)
DEMO_MODULES := demo_cvi_data

.PHONY: help setup up down restart logs ps init-db upgrade-demo reset-db destroy

help: ## Muestra los comandos disponibles
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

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
	$(COMPOSE) stop odoo
	$(RUN) db init $(ODOO_DB) $(INIT_FLAGS) --language $(ODOO_LANG) --country $(ODOO_COUNTRY) --password $(ODOO_ADMIN_PASSWORD)
	$(RUN) module install -d $(ODOO_DB) $(MODULES)
	$(RUN) module install -d $(ODOO_DB) $(DEMO_MODULES)
	$(COMPOSE) up -d odoo

upgrade-demo: ## Aplica cambios del módulo de datos de la demo
	$(COMPOSE) stop odoo
	$(RUN) module upgrade -d $(ODOO_DB) $(DEMO_MODULES)
	$(COMPOSE) up -d odoo

reset-db: ## BORRA la base de la demo y la vuelve a crear desde cero
	@read -p "Esto elimina la base '$(ODOO_DB)'. ¿Continuar? [s/N] " ans && [ "$$ans" = "s" ]
	$(MAKE) init-db INIT_FLAGS=--force

destroy: ## BORRA contenedores y volúmenes (base de datos incluida)
	@read -p "Esto elimina TODOS los datos. ¿Continuar? [s/N] " ans && [ "$$ans" = "s" ]
	$(COMPOSE) down -v
