WITH dim_outer_package_type__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.warehouse__package_types`
)

, dim_outer_package_type__rename AS (
  SELECT
  package_type_id AS outer_package_type_key
  , package_type_name AS outer_package_type_name
  FROM dim_outer_package_type__source
)

, dim_outer_package_type__cast_type AS (
  SELECT
  CAST(outer_package_type_key AS INTEGER) AS outer_package_type_key
  , CAST(outer_package_type_name AS STRING) AS outer_package_type_name
  FROM dim_outer_package_type__rename
)

, dim_outer_package_type__add_undefined_row AS (
  SELECT
  outer_package_type_key
  , outer_package_type_name
  FROM dim_outer_package_type__cast_type

  UNION ALL
  SELECT
  0 AS outer_package_type_key
  , 'Undefined' AS outer_package_type_name

  UNION ALL
  SELECT
  -1 AS outer_package_type_key
  , 'Invalid' AS outer_package_type_name
)

SELECT
outer_package_type_key
, outer_package_type_name
FROM dim_outer_package_type__add_undefined_row