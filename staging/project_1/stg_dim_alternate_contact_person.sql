WITH dim_alternate_contact_person__source AS (
  SELECT
    *
  FROM `vit-lam-data.wide_world_importers.application__people`
),

dim_alternate_contact_person__rename AS (
  SELECT
    person_id AS alternate_contact_person_key,
    full_name AS alternate_contact_person_name
  FROM dim_alternate_contact_person__source
),

dim_alternate_contact_person__cast_type AS (
  SELECT
    CAST(alternate_contact_person_key AS INTEGER) AS alternate_contact_person_key,
    CAST(alternate_contact_person_name AS STRING) AS alternate_contact_person_name
  FROM dim_alternate_contact_person__rename
),

dim_alternate_contact_person__add_undefined_row AS (
  SELECT
    alternate_contact_person_key,
    alternate_contact_person_name
  FROM dim_alternate_contact_person__cast_type
  
  UNION ALL
  SELECT 
    0 AS alternate_contact_person_key,
    'Undefined' AS alternate_contact_person_name

  UNION ALL
  SELECT
    -1 AS alternate_contact_person_key,
    'Invalid' AS alternate_contact_person_name
)

SELECT 
  alternate_contact_person_key,
  alternate_contact_person_name
FROM dim_alternate_contact_person__add_undefined_row
