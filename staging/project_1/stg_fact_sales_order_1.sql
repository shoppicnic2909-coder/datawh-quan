WITH fact_sales_order__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.sales__orders`
)

, fact_sales_order__rename AS (
  SELECT
  order_id AS order_key
  , is_undersupply_backordered AS is_undersupply_backordered_boolean
  , customer_id AS customer_key
  , salesperson_person_id AS salesperson_person_key
  , picked_by_person_id AS picked_by_person_key
  , contact_person_id AS contact_person_key
  , order_date AS order_date
  , expected_delivery_date AS expected_delivery_date
  , picking_completed_when AS order_picking_completed_when
  FROM fact_sales_order__source
)

, fact_sales_order__cast_type AS (
  SELECT
  CAST(order_key AS INTEGER) AS order_key
  , CAST(is_undersupply_backordered_boolean AS BOOLEAN) AS is_undersupply_backordered_boolean
  , CAST(customer_key AS INTEGER) AS customer_key
  , CAST(salesperson_person_key AS INTEGER) AS salesperson_person_key
  , CAST(picked_by_person_key AS INTEGER) AS picked_by_person_key
  , CAST(contact_person_key AS INTEGER) AS contact_person_key
  , CAST(order_date AS DATE) AS order_date
  , CAST(expected_delivery_date AS DATE) AS expected_delivery_date
  , CAST(order_picking_completed_when AS DATETIME) AS order_picking_completed_when
  FROM fact_sales_order__rename
)

, fact_sales_order__convert AS (
  SELECT
  *
  , CASE
      WHEN fact_sales_order__cast_type.is_undersupply_backordered_boolean IS TRUE THEN "Is Undersupply Backordered"
      WHEN fact_sales_order__cast_type.is_undersupply_backordered_boolean IS FALSE THEN "Not Undersupply Backordered"
      ELSE 'Invalid' END
    AS is_undersupply_backordered
  FROM fact_sales_order__cast_type
)

SELECT
order_key
, is_undersupply_backordered
, customer_key
, fact_sales_order.salesperson_person_key
, fact_sales_order.picked_by_person_key
, fact_sales_order.contact_person_key
, order_date
, expected_delivery_date
, order_picking_completed_when

FROM fact_sales_order__convert AS fact_sales_order
LEFT JOIN {{ref("stg_dim_salesperson_person")}} AS dim_salesperson_person
 ON fact_sales_order.salesperson_person_key = dim_salesperson_person.salesperson_person_key
LEFT JOIN {{ref("stg_dim_picked_by_person")}} AS dim_picked_by_person
 ON fact_sales_order.picked_by_person_key = dim_picked_by_person.picked_by_person_key
LEFT JOIN {{ref("stg_dim_contact_person")}} AS dim_contact_person
 ON fact_sales_order.contact_person_key = dim_contact_person.contact_person_key
