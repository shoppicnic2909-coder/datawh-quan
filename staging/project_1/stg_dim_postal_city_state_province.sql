WITH dim_postal_city_state_province__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__state_provinces`
)

, dim_postal_city_state_province__rename AS (
  SELECT
  state_province_id AS postal_city_state_province_key
  , state_province_name AS postal_city_state_province_name
  FROM dim_postal_city_state_province__source
)

, dim_postal_city_state_province__cast_type AS (
  SELECT 
  CAST(postal_city_state_province_key AS INTEGER) AS postal_city_state_province_key
  , CAST(postal_city_state_province_name AS STRING) AS postal_city_state_province_name
  FROM dim_postal_city_state_province__rename
)

,dim_postal_city_state_province__add_undefined_record AS (
  SELECT 
  postal_city_state_province_key
  , postal_city_state_province_name
  FROM dim_postal_city_state_province__cast_type

  UNION ALL
  SELECT
  0 AS postal_city_state_province_key
  , 'Undefined' AS postal_city_state_province_name

  UNION ALL
  SELECT
  -1 AS postal_city_state_province_key
  , 'Invalid' AS postal_city_state_province_name
)

SELECT
postal_city_state_province_key
, postal_city_state_province_name
FROM dim_postal_city_state_province__add_undefined_record