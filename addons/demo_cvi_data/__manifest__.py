{
    "name": "Datos demo: Compras, Ventas e Inventario",
    "version": "19.0.1.0.0",
    "summary": "Papas S.A.C.: empresa, contactos, snacks en bolsa, stock "
               "inicial y reglas de reabastecimiento para la demostración",
    "author": "Fernando Montecinos",
    "category": "Hidden",
    "license": "LGPL-3",
    "depends": [
        "sale_management",
        "sale_stock",
        "purchase_stock",
        "stock_account",
        "l10n_pe",
    ],
    # El orden importa: cada archivo usa registros de los anteriores
    "data": [
        "data/res_company_data.xml",
        "data/stock_warehouse_data.xml",
        "data/res_partner_data.xml",
        "data/product_category_data.xml",
        "data/product_data.xml",
        "data/product_supplierinfo_data.xml",
        "data/stock_orderpoint_data.xml",
        "data/stock_quant_data.xml",
    ],
    "installable": True,
    "application": False,
}
