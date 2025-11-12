WITH dim_primary_contact_person__source AS (
  SELECT
  *
  FROM `vit-lam-data.wide_world_importers.application__people`
)

, dim_primary_contact_person__rename AS (
  SELECT
  person_id AS primary_contact_person_key
  , full_name AS primary_contact_person_name
  FROM dim_primary_contact_person__source
)

, dim_primary_contact_person__cast_type AS (
  SELECT
  CAST(primary_contact_person_key AS INTEGER) AS primary_contact_person_key
  , CAST(primary_contact_person_name AS STRING) AS primary_contact_person_name
  FROM dim_primary_contact_person__rename
)

, dim_primary_contact_person__add_undefined_row AS (
  SELECT
  primary_contact_person_key
  , primary_contact_person_name
  FROM dim_primary_contact_person__cast_type
  
  UNION ALL
  SELECT 
  0 AS primary_contact_person_key
  , 'Undefined' AS primary_contact_person_name

  UNION ALL
  SELECT
  -1 AS primary_contact_person_key
  , 'Invalid' AS primary_contact_person_name
)

SELECT 
primary_contact_person_key
, primary_contact_person_name
FROM dim_primary_contact_person__add_undefined_row