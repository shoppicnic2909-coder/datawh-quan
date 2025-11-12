WITH dim_supplier__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.purchasing__suppliers`
)

, dim_supplier__rename AS (
  SELECT
  supplier_id AS supplier_key
  , supplier_name AS supplier_name
  , supplier_category_id AS supplier_category_key
  , delivery_method_id AS delivery_method_key
  , primary_contact_person_id AS primary_contact_person_key
  , alternate_contact_person_id AS alternate_contact_person_key
  , delivery_city_id AS delivery_city_key
  , postal_city_id AS postal_city_key
  FROM dim_supplier__source
)

, dim_supplier__cast_type AS (
  SELECT
  CAST(supplier_key AS INTEGER) AS supplier_key
  , CAST(supplier_name AS STRING) AS supplier_name
  , CAST(supplier_category_key AS INTEGER) AS supplier_category_key
  , CAST(delivery_method_key AS INTEGER) AS delivery_method_key
  , CAST(primary_contact_person_key AS INTEGER) AS primary_contact_person_key
  , CAST(alternate_contact_person_key AS INTEGER) AS alternate_contact_person_key
  , CAST(delivery_city_key AS INTEGER) AS delivery_city_key
  , CAST(postal_city_key AS INTEGER) AS postal_city_key
  FROM dim_supplier__rename
)

, dim_supplier__add_undefined_row AS (
  SELECT 
  supplier_key
  , supplier_name
  , supplier_category_key
  , COALESCE(delivery_method_key,0) AS delivery_method_key
  , primary_contact_person_key
  , alternate_contact_person_key
  , delivery_city_key
  , postal_city_key
  FROM dim_supplier__cast_type

  UNION ALL
  SELECT
  0 AS supplier_key
  , 'Undefined' AS supplier_name
  , 0 AS supplier_category_key
  , 0 AS delivery_method_key
  , 0 AS primary_contact_person_key
  , 0 AS alternate_contact_person_key
  , 0 AS delivery_city_key
  , 0 AS postal_city_key

  UNION ALL
  SELECT
  -1 AS supplier_key
  , 'Invalid' AS supplier_name
  , -1 AS supplier_category_key
  , -1 AS delivery_method_key
  , -1 AS primary_contact_person_key
  , -1 AS alternate_contact_person_key
  , -1 AS delivery_city_key
  , -1 AS postal_city_key
)

SELECT
supplier_key
, supplier_name
, dim_supplier.supplier_category_key
, COALESCE(dim_supplier_category.supplier_category_name,'Invalid') AS supplier_category_name
, COALESCE(dim_supplier.delivery_method_key,-1) AS delivery_method_key
, COALESCE(dim_delivery_method.delivery_method_name,'Invalid') AS delivery_method_name
, dim_supplier.primary_contact_person_key
, COALESCE(dim_primary_contact_person.primary_contact_person_name,'Invalid') AS primary_contact_person_name
, dim_supplier.alternate_contact_person_key
,COALESCE(dim_alternate_contact_person.alternate_contact_person_name,'Invalid') AS alternate_contact_person_name
, dim_supplier.delivery_city_key
, COALESCE(dim_delivery_city.delivery_city_name,'Invalid') AS delivery_city_name
, dim_delivery_city.delivery_city_state_province_key AS delivery_city_state_province_key
, COALESCE(dim_delivery_city_state_province.delivery_city_state_province_name,'Invalid') AS delivery_city_state_province_name
, dim_supplier.postal_city_key
, COALESCE(dim_postal_city.postal_city_name,'Invalid') AS postal_city_name
, dim_postal_city.postal_city_state_province_key
, COALESCE(dim_postal_city_state_province.postal_city_state_province_name,'Invalid') AS postal_city_state_province_name


FROM dim_supplier__add_undefined_row AS dim_supplier
LEFT JOIN {{ref("stg_dim_supplier_category")}} AS dim_supplier_category
 ON dim_supplier.supplier_category_key=dim_supplier_category.supplier_category_key
LEFT JOIN {{ref("stg_dim_delivery_method")}} AS dim_delivery_method
 ON dim_supplier.delivery_method_key=dim_delivery_method.delivery_method_key
LEFT JOIN {{ref("stg_dim_primary_contact_person")}} AS dim_primary_contact_person
 ON dim_supplier.primary_contact_person_key=dim_primary_contact_person.primary_contact_person_key
LEFT JOIN {{ref("stg_dim_alternate_contact_person")}} AS dim_alternate_contact_person
 ON dim_supplier.alternate_contact_person_key=dim_alternate_contact_person.alternate_contact_person_key
LEFT JOIN {{ref("stg_dim_delivery_city")}} AS dim_delivery_city
 ON dim_supplier.delivery_city_key=dim_delivery_city.delivery_city_key
LEFT JOIN {{ref("stg_dim_delivery_city_state_province")}} AS dim_delivery_city_state_province
 ON dim_delivery_city.delivery_city_state_province_key=dim_delivery_city_state_province.delivery_city_state_province_key
LEFT JOIN {{ref("stg_dim_postal_city")}} AS dim_postal_city
 ON dim_supplier.postal_city_key=dim_postal_city.postal_city_key
LEFT JOIN {{ref("stg_dim_postal_city_state_province")}} AS dim_postal_city_state_province
 ON dim_postal_city.postal_city_state_province_key = dim_postal_city_state_province.postal_city_state_province_key