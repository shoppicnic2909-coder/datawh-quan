WITH dim_salesperson_person__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__people`
)

, dim_salesperson_person__rename AS (
  SELECT
  person_id AS salesperson_person_key
  FROM dim_salesperson_person__source
)

, dim_salesperson_person__cast_type AS (
  SELECT
  CAST(salesperson_person_key AS INTEGER) AS salesperson_person_key
  FROM dim_salesperson_person__rename
)

SELECT
salesperson_person_key
FROM dim_salesperson_person__cast_type
