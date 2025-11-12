WITH dim_unit_package_type__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.warehouse__package_types`
)

, dim_unit_package_type__rename AS (
  SELECT
  package_type_id AS unit_package_type_key
  , package_type_name AS unit_package_type_name
  FROM dim_unit_package_type__source
)

, dim_unit_package_type__cast_type AS (
  SELECT
  CAST(unit_package_type_key AS INTEGER) AS unit_package_type_key
  , CAST(unit_package_type_name AS STRING) AS unit_package_type_name
  FROM dim_unit_package_type__rename
)

, dim_unit_package_type__add_undefined_row AS (
  SELECT
  unit_package_type_key
  , unit_package_type_name
  FROM dim_unit_package_type__cast_type

  UNION ALL
  SELECT
  0 AS unit_package_type_key
  , 'Undefined' AS unit_package_type_name

  UNION ALL
  SELECT
  -1 AS unit_package_type_key
  , 'Invalid' AS unit_package_type_name
)

SELECT
unit_package_type_key
, unit_package_type_name
FROM dim_unit_package_type__add_undefined_row