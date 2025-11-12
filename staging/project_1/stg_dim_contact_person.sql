WITH dim_contact_person__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__people`
)

, dim_contact_person__rename AS (
  SELECT
  person_id AS contact_person_key
  FROM dim_contact_person__source
)

, dim_contact_person__cast_type AS (
  SELECT
  CAST(contact_person_key AS INTEGER) AS contact_person_key
  FROM dim_contact_person__rename
)

SELECT
contact_person_key
FROM dim_contact_person__cast_type
