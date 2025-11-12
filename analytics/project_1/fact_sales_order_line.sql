WITH fact_sales_order_line__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.sales__order_lines`
)

, fact_sales_order_line__rename AS (
  SELECT
  order_line_id AS sales_order_line_key
  , description AS description
  , quantity AS quantity
  , unit_price AS unit_price
  , tax_rate AS tax_rate
  , stock_item_id AS product_key
  , order_id AS order_key
  , picking_completed_when AS line_picking_completed_when
  FROM fact_sales_order_line__source
)

, fact_sales_order_line__cast_type AS (
  SELECT
  CAST(sales_order_line_key AS INTEGER) AS sales_order_line_key
  , CAST(description AS STRING) AS description
  , CAST(quantity AS INTEGER) AS quantity
  , CAST(unit_price AS FLOAT64) AS unit_price
  , CAST(tax_rate AS FLOAT64) AS tax_rate
  , CAST(product_key AS INTEGER) AS product_key
  , CAST(order_key AS INTEGER) AS order_key
  , CAST(line_picking_completed_when AS DATETIME) AS line_picking_completed_when
  FROM fact_sales_order_line__rename
)

, fact_sales_order_line__caculated AS (
  SELECT
  sales_order_line_key
  , description
  , quantity
  , unit_price
  , quantity * unit_price AS gross_amount
  , tax_rate
  , product_key
  , order_key
  , line_picking_completed_when
  FROM fact_sales_order_line__cast_type
)
SELECT
fact_sales_order_line.sales_order_line_key
, fact_sales_order_line.description
, fact_sales_order_line.quantity
, fact_sales_order_line.unit_price
, fact_sales_order_line.tax_rate
, fact_sales_order_line.gross_amount
, COALESCE(fact_sales_order_line.product_key,-1) AS product_key
, dim_product.supplier_key
, dim_product.color_key
, dim_product.unit_package_key
, dim_product.outer_package_key
, fact_sales_order.order_key
, COALESCE(fact_sales_order.is_undersupply_backordered,"Invalid") AS is_undersupply_backordered
, fact_sales_order.customer_key
, COALESCE(fact_sales_order.salesperson_person_key,-1) AS salesperson_person_key
, COALESCE(fact_sales_order.picked_by_person_key,-1) AS picked_by_person_key
, fact_sales_order.contact_person_key
, fact_sales_order.order_date
, fact_sales_order.expected_delivery_date
, fact_sales_order.order_picking_completed_when
, line_picking_completed_when

FROM fact_sales_order_line__caculated AS fact_sales_order_line
LEFT JOIN {{ref("dim_product_1")}} AS dim_product
 ON fact_sales_order_line.product_key = dim_product.product_key
LEFT JOIN {{ref("dim_supplier_1")}} AS dim_supplier
 ON dim_product.supplier_key = dim_supplier.supplier_key
LEFT JOIN {{ref("stg_dim_color")}} AS dim_color
 ON dim_product.color_key = dim_color.color_key
LEFT JOIN {{ref("stg_dim_unit_package_type")}} AS dim_unit_package_type
 ON dim_product.unit_package_key = dim_unit_package_type.unit_package_type_key
LEFT JOIN {{ref("stg_dim_outer_package_type")}} AS dim_outer_package_type
 ON dim_product.outer_package_key = dim_outer_package_type.outer_package_type_key
LEFT JOIN {{ref("stg_fact_sales_order_1")}} AS fact_sales_order
 ON fact_sales_order_line.order_key = fact_sales_order.order_key

