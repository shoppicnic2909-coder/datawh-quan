WITH dim_product__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.warehouse__stock_items`
)

, dim_product__rename AS (
  SELECT
  stock_item_id AS product_key
  , stock_item_name AS product_name
  , is_chiller_stock AS is_chiller_stock_boolean
  , tax_rate AS tax_rate
  , unit_price AS unit_price
  , recommended_retail_price AS recommended_retail_price
  , lead_time_days AS lead_time_days
  , supplier_id AS supplier_key
  , color_id AS color_key
  , unit_package_id AS unit_package_key
  , outer_package_id AS outer_package_key

  FROM dim_product__source
)

,dim_product__cast_type AS (
  SELECT
  CAST(product_key AS INTEGER) AS product_key
  , CAST(product_name AS STRING) AS product_name
  , CAST(is_chiller_stock_boolean AS BOOLEAN) AS is_chiller_stock_boolean
  , CAST(tax_rate AS FLOAT64) AS tax_rate
  , CAST(unit_price AS FLOAT64) AS unit_price
  , CAST(recommended_retail_price AS FLOAT64) AS recommended_retail_price
  , CAST(lead_time_days AS INTEGER) AS lead_time_days
  , CAST(supplier_key AS INTEGER) AS supplier_key
  , CAST(color_key AS INTEGER) AS color_key
  , CAST(unit_package_key AS INTEGER) AS unit_package_key
  , CAST(outer_package_key AS INTEGER) AS outer_package_key
  FROM dim_product__rename
)

, dim_product__convert AS (
  SELECT
  *
  , CASE
      WHEN dim_product__cast_type.is_chiller_stock_boolean IS TRUE THEN 'Is Chiller Stock'
      WHEN dim_product__cast_type.is_chiller_stock_boolean IS FALSE THEN 'Not Chiller Stock'
      ELSE 'Invalid' END
    AS is_chiller_stock
  FROM dim_product__cast_type
)

, dim_product__add_undefined_row AS (
  SELECT
  product_key
  , product_name
  , is_chiller_stock
  , tax_rate
  , unit_price
  , recommended_retail_price
  , lead_time_days
  , supplier_key
  , COALESCE(color_key,0) AS color_key
  , unit_package_key
  , outer_package_key
  FROM dim_product__convert

  UNION ALL
  SELECT
  0 AS product_key
  , 'Undefined' AS product_name
  , 'Undefined' AS is_chiller_stock
  , 0 AS tax_rate
  , 0 AS unit_price
  , 0 AS recommended_retail_price
  , 0 AS lead_time_days
  , 0 AS supplier_key
  , 0 AS color_key
  , 0 AS unit_package_key
  , 0 AS outer_package_key

  UNION ALL
  SELECT
  -1 AS product_key
  , 'Invalid' AS product_name
  , 'Invalid' AS is_chiller_stock
  , -1 AS tax_rate
  , -1 AS unit_price
  , -1 AS recommended_retail_price
  , -1 AS lead_time_days
  , -1 AS supplier_key
  , -1 AS color_key
  , -1 AS unit_package_key
  , -1 AS outer_package_key
)

SELECT
product_key
, product_name
, is_chiller_stock
, tax_rate
, unit_price
, recommended_retail_price
, lead_time_days
, dim_product.supplier_key
, COALESCE(dim_supplier.supplier_name,'Invalid') AS supplier_name
, dim_supplier.supplier_category_key
, COALESCE(dim_supplier_category.supplier_category_name,'Invalid') AS supplier_category_name
, dim_supplier.delivery_method_key
, COALESCE(dim_delivery_method.delivery_method_name, 'Invalid') AS delivery_method_name
, dim_supplier.primary_contact_person_key
, COALESCE(dim_primary_contact_person.primary_contact_person_name,'Invalid') AS primary_contact_person_name
, dim_supplier.alternate_contact_person_key
, COALESCE(dim_alternate_contact_person.alternate_contact_person_name, 'Invalid') AS alternate_contact_person_name 
, dim_supplier.delivery_city_key
, COALESCE(dim_delivery_city.delivery_city_name,'Invalid') AS delivery_city_name
, dim_delivery_city.delivery_city_state_province_key
, COALESCE(dim_delivery_city_state_province.delivery_city_state_province_name,'Invalid') AS delivery_city_state_province_name
, dim_supplier.postal_city_key
, COALESCE(dim_postal_city.postal_city_name,'Invalid') AS postal_city_name
, dim_postal_city.postal_city_state_province_key
, COALESCE(dim_postal_city_state_province.postal_city_state_province_name,'Invalid') AS postal_city_state_province_name 
, COALESCE(dim_product.color_key,-1) AS color_key
, COALESCE(dim_color.color_name,'Invalid') AS color_name
, dim_product.unit_package_key
, COALESCE(dim_unit_package_type.unit_package_type_name,'Invalid') AS unit_package_type_name
, dim_product.outer_package_key
, COALESCE(dim_outer_package_type.outer_package_type_name,'Invalid') AS outer_package_type_name

FROM dim_product__add_undefined_row AS dim_product
LEFT JOIN {{ref('dim_supplier_1')}} AS dim_supplier
 ON dim_product.supplier_key = dim_supplier.supplier_key
LEFT JOIN {{ref("stg_dim_supplier_category")}} AS dim_supplier_category
 ON dim_supplier.supplier_category_key = dim_supplier_category.supplier_category_key
LEFT JOIN {{ref("stg_dim_delivery_method")}} AS dim_delivery_method
 ON dim_supplier.delivery_method_key=dim_delivery_method.delivery_method_key
LEFT JOIN {{ref("stg_dim_primary_contact_person")}} AS dim_primary_contact_person
 ON dim_supplier.primary_contact_person_key = dim_primary_contact_person.primary_contact_person_key
LEFT JOIN {{ref("stg_dim_alternate_contact_person")}} AS dim_alternate_contact_person
 ON dim_supplier.alternate_contact_person_key = dim_alternate_contact_person.alternate_contact_person_key
LEFT JOIN {{ref("stg_dim_delivery_city")}} AS dim_delivery_city
 ON dim_supplier.delivery_city_key = dim_delivery_city.delivery_city_key
LEFT JOIN {{ref("stg_dim_delivery_city_state_province")}} AS dim_delivery_city_state_province
 ON dim_delivery_city.delivery_city_state_province_key = dim_delivery_city_state_province.delivery_city_state_province_key
LEFT JOIN {{ref("stg_dim_postal_city")}} AS dim_postal_city
 ON dim_supplier.postal_city_key = dim_postal_city.postal_city_key
LEFT JOIN {{ref("stg_dim_postal_city_state_province")}} AS dim_postal_city_state_province
 ON dim_postal_city.postal_city_state_province_key=dim_postal_city_state_province.postal_city_state_province_key
LEFT JOIN {{ref("stg_dim_color")}} AS dim_color
 ON dim_product.color_key = dim_color.color_key
LEFT JOIN {{ref("stg_dim_unit_package_type")}} AS dim_unit_package_type
 ON dim_product.unit_package_key= dim_unit_package_type.unit_package_type_key
LEFT JOIN {{ref("stg_dim_outer_package_type")}} AS dim_outer_package_type
 ON dim_product.outer_package_key = dim_outer_package_type.outer_package_type_key