WITH dim_delivery_city__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__cities` 
)

,dim_delivery_city__rename AS (
  SELECT
  city_id AS delivery_city_key
  , city_name AS delivery_city_name
  , state_province_id AS delivery_city_state_province_key
  FROM dim_delivery_city__source
)

, dim_delivery_city__cast_type AS (
  SELECT
  CAST(delivery_city_key AS INTEGER) AS delivery_city_key
  , CAST(delivery_city_name AS STRING) AS delivery_city_name
  , CAST(delivery_city_state_province_key AS INTEGER) AS delivery_city_state_province_key
  FROM dim_delivery_city__rename
)

, dim_delivery_city__undefined_record AS (
  SELECT
  delivery_city_key
  , delivery_city_name
  , delivery_city_state_province_key
  FROM dim_delivery_city__cast_type

  UNION ALL
  SELECT
  0 AS delivery_city_key
  , 'Undefined' AS delivery_city_name
  , 0 AS delivery_city_state_province_key

  UNION ALL
  SELECT
  -1 AS delivery_city_key
  , 'Invalid' AS delivery_city_name
  , -1 AS delivery_city_state_province_key
)

SELECT
delivery_city_key
, delivery_city_name
, dim_delivery_city.delivery_city_state_province_key
FROM dim_delivery_city__undefined_record AS dim_delivery_city