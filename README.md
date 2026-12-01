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

**3. Crear la base de datos** en español, con Perú como país de la empresa:

```bash
docker compose exec odoo odoo db init demo --language es_419 --country PE --password admin
```

**4. Instalar las apps** (Ventas, Compras, Inventario y Facturación):

```bash
docker compose exec odoo odoo module install -d demo sale_management purchase stock account
```

**5. Cargar los datos de la demo** (empresa, contactos, productos, stock y reglas de reabastecimiento):

```bash
docker compose exec odoo odoo module install -d demo demo_cvi_data
```

**6. Reiniciar Odoo** para que tome la base nueva:

```bash
docker compose restart odoo
```

Abrir http://localhost:8069 e ingresar con usuario `admin` y contraseña `admin`.

> Los pasos 3 a 6 equivalen a `make init-db`. Ejecutar `make help` para ver todos los atajos.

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

| Producto | Stock inicial | Configuración |
|---|---|---|
| Laptop, monitor, mouse, teclado | Sí | Almacenables; reglas mín./máx. en laptop y mouse |
| Impresora multifuncional | 0 | Regla mín. 2 / máx. 6 |
| Silla ergonómica | 0 | Rutas MTO + Comprar |
| Servicio de instalación | — | Servicio, facturado al confirmar |

Además: empresa, 3 proveedores y 3 clientes con RUC, categorías con costo promedio (AVCO).

Todos los nombres, RUC y correos son ficticios.
