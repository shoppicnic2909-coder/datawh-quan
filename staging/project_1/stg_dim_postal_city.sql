WITH dim_postal_city__source AS (
  SELECT 
  *
  FROM `vit-lam-data.wide_world_importers.application__cities`
)

, dim_postal_city__rename AS (
  SELECT
  city_id AS postal_city_key
  , city_name AS postal_city_name
  , state_province_id AS postal_city_state_province_key
  FROM dim_postal_city__source
)

, dim_postal_city__cast_type AS (
  SELECT
  CAST(postal_city_key AS INTEGER) AS postal_city_key
  , CAST(postal_city_name AS STRING) AS postal_city_name
  , CAST(postal_city_state_province_key AS INTEGER) AS postal_city_state_province_key
  FROM dim_postal_city__rename
)

, dim_postal_city__add_undefined_record AS (
  SELECT
  postal_city_key
  , postal_city_name
  , postal_city_state_province_key
  FROM dim_postal_city__cast_type

  UNION ALL
  SELECT
  0 AS postal_city_key
  , 'Undefined' AS postal_city_name
  , 0 AS postal_city_state_province_key

  UNION ALL
  SELECT
  -1 AS postal_city_key
  , 'Invalid' AS postal_city_name
  , -1 AS postal_city_state_province_key
)

SELECT 
postal_city_key
, postal_city_name
, dim_postal_city.postal_city_state_province_key
FROM dim_postal_city__add_undefined_record AS dim_postal_city