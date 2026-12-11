# prueba_odoo19

Entorno de demostración funcional de **Odoo 19 Community** para los procesos de **Compras, Ventas e Inventario**, con localización de **Perú** (`l10n_pe`).

## Requisitos

- Docker con Docker Compose
- Puerto `8069` libre

## Levantar el entorno

**1. Crear el archivo de variables** y cambiar `POSTGRES_PASSWORD` por una clave propia:

```bash
cp .env.example .env
```

**2. Levantar los contenedores** (PostgreSQL 16 + Odoo 19):

```bash
docker compose up -d
```

**3. Detener el servidor Odoo** mientras se crea la base, para que sus tareas programadas no interfieran con la instalación:

```bash
docker compose stop odoo
```

Los pasos 4 a 6 corren en un contenedor temporal (`run --rm`). `--entrypoint odoo` evita que el script de la imagen agregue argumentos de conexión al final del comando.

**4. Crear la base de datos** en español, con Perú como país de la empresa:

```bash
docker compose run --rm --entrypoint odoo odoo db init demo --language es_419 --country PE --password admin
```

**5. Instalar las apps** (Ventas, Compras, Inventario y Facturación):

```bash
docker compose run --rm --entrypoint odoo odoo module install -d demo sale_management purchase stock account
```

**6. Cargar los datos de la demo** (empresa, contactos, productos, stock y reglas de reabastecimiento):

```bash
docker compose run --rm --entrypoint odoo odoo module install -d demo demo_cvi_data
```

**7. Volver a levantar Odoo:**

```bash
docker compose up -d odoo
```

Abrir http://localhost:8069 e ingresar con usuario `admin` y contraseña `admin`.

> Los pasos 3 a 7 equivalen a `make init-db`. Ejecutar `make help` para ver todos los atajos.

## Estructura

```
├── docker-compose.yml        # Servicios db (PostgreSQL) y odoo
├── config/odoo.conf          # Configuración del servidor Odoo
├── .env.example              # Variables de entorno (copiar a .env)
├── Makefile                  # Atajos de los comandos anteriores
└── addons/
    └── demo_cvi_data/        # Módulo con los datos de la demo (solo XML)
```

## Datos incluidos

Empresa ficticia **Papas S.A.C.**, distribuidora de snacks en bolsa en Lima.

| Producto | Stock inicial | Configuración |
|---|---|---|
| Papas fritas clásicas 150 g | 200 | Regla mín. 300 / máx. 1000 (queda bajo el mínimo) |
| Mixto en bolsa 150 g | 1000 | Regla mín. 200 / máx. 1500 |
| Tocino crocante, chifles, camote frito, maní salado | 1000 c/u | — |

Además: 3 proveedores y 3 clientes con RUC, y la categoría "Snacks en bolsa" con costo promedio (AVCO).

Todos los nombres, RUC y correos son ficticios.
