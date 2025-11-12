WITH dim_picked_by_person__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__people`
)

, dim_picked_by_person__rename AS (
  SELECT
  person_id AS picked_by_person_key
  FROM dim_picked_by_person__source
)

, dim_picked_by_person__cast_type AS (
  SELECT
  CAST(picked_by_person_key AS INTEGER) AS picked_by_person_key
  FROM dim_picked_by_person__rename
)

SELECT
picked_by_person_key
FROM dim_picked_by_person__cast_type
