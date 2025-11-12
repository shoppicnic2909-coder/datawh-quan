WITH dim_delivery_city_state_province__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__state_provinces`
)

, dim_delivery_city_state_province__rename AS (
  SELECT
  state_province_id AS delivery_city_state_province_key
  , state_province_name AS delivery_city_state_province_name
  FROM dim_delivery_city_state_province__source
)

, dim_delivery_city_state_province__cast_type AS (
  SELECT 
  CAST(delivery_city_state_province_key AS INTEGER) AS delivery_city_state_province_key
  , CAST(delivery_city_state_province_name AS STRING) AS delivery_city_state_province_name
  FROM dim_delivery_city_state_province__rename
)

,dim_delivery_city_state_province__add_undefined_record AS (
  SELECT 
  delivery_city_state_province_key
  , delivery_city_state_province_name
  FROM dim_delivery_city_state_province__cast_type

  UNION ALL
  SELECT
  0 AS delivery_city_state_province_key
  , 'Undefined' AS delivery_city_state_province_name

  UNION ALL
  SELECT
  -1 AS delivery_city_state_province_key
  , 'Invalid' AS delivery_city_state_province_name
)

SELECT
delivery_city_state_province_key
, delivery_city_state_province_name
FROM dim_delivery_city_state_province__add_undefined_record