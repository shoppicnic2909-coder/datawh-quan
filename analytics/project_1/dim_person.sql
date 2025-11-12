WITH dim_person__source AS (
  SELECT 
  *
  FROM `vit-lam-data.wide_world_importers.application__people`
)

, dim_person__rename AS (
  SELECT
  person_id AS person_key
  , full_name AS person_name
  , is_permitted_to_logon AS is_permitted_to_logon_boolean
  , is_external_logon_provider AS is_external_logon_provider_boolean
  , is_system_user AS is_system_user_boolean
  , is_employee AS is_employee_boolean
  , is_salesperson AS is_salesperson_boolean
  FROM dim_person__source
)

, dim_person__cast_type AS (
  SELECT
  CAST(person_key AS INTEGER) AS person_key
  , CAST(person_name AS STRING) AS person_name
  , CAST(is_permitted_to_logon_boolean AS BOOLEAN) AS is_permitted_to_logon_boolean
  , CAST(is_external_logon_provider_boolean AS BOOLEAN) AS is_external_logon_provider_boolean
  , CAST(is_system_user_boolean AS BOOLEAN) AS is_system_user_boolean
  , CAST(is_employee_boolean AS BOOLEAN) AS is_employee_boolean
  , CAST(is_salesperson_boolean AS BOOLEAN) AS is_salesperson_boolean 
  FROM dim_person__rename
)

, dim_person__convert AS (
  SELECT 
  person_key
  , person_name
  , CASE
      WHEN dim_person__cast_type.is_permitted_to_logon_boolean IS TRUE THEN 'Is Permitted To Logon'
      WHEN dim_person__cast_type.is_permitted_to_logon_boolean IS FALSE THEN 'Not Permitted To Logon'
      ELSE 'Invalid' END
    AS is_permitted_to_logon
  , CASE
      WHEN dim_person__cast_type.is_external_logon_provider_boolean IS TRUE THEN 'Is External Logon Provider'
      WHEN dim_person__cast_type.is_external_logon_provider_boolean IS FALSE THEN 'Not External Logon Provider'
      ELSE 'Invalid' END
    AS is_external_logon_provider
  , CASE 
      WHEN dim_person__cast_type.is_system_user_boolean IS TRUE THEN 'Is System User'
      WHEN dim_person__cast_type.is_system_user_boolean IS FALSE THEN 'Not System User'
      ELSE 'Invalid' END
    AS is_system_user
  , CASE
      WHEN dim_person__cast_type.is_employee_boolean IS TRUE THEN 'Is Employee'
      WHEN dim_person__cast_type.is_employee_boolean IS FALSE THEN 'Not Employee'
      ELSE 'Invalid' END
    AS is_employee
  , CASE
      WHEN dim_person__cast_type.is_salesperson_boolean IS TRUE THEN 'Is Salesperson'
      WHEN dim_person__cast_type.is_salesperson_boolean IS FALSE THEN 'Not Salesperson'
      ELSE 'Invalid' END
    AS is_salesperson
  FROM dim_person__cast_type
)

, dim_person__add_undefined_row AS (
  SELECT
  person_key
  , person_name
  , is_permitted_to_logon
  , is_external_logon_provider
  , is_system_user
  , is_employee
  , is_salesperson
  FROM dim_person__convert

  UNION ALL
  SELECT 
  0 AS person_key
  , 'Undefined' AS person_name
  , 'Undefined' AS is_permitted_to_logon
  , 'Undefined' AS is_external_logon_provider
  , 'Undefined' AS is_system_user
  , 'Undefined' AS is_employee
  , 'Undefined' AS is_salesperson

  UNION ALL
  SELECT
  -1 AS person_key
  , 'Invalid' AS person_name
  , 'Invalid' AS is_permitted_to_logon
  , 'Invalid' AS is_external_logon_provider
  , 'Invalid' AS is_system_user
  , 'Invalid' AS is_employee
  , 'Invalid' AS is_salesperson
)


SELECT
 person_key
 , person_name
 , is_permitted_to_logon
 , is_external_logon_provider
 , is_system_user
 , is_employee
 , is_salesperson
FROM dim_person__add_undefined_row