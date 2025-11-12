WITH dim_customer__source AS (
  SELECT 
  *
  FROM `vit-lam-data.wide_world_importers.sales__customers`
)

,dim_customer__rename AS (
  SELECT
  customer_id AS customer_key
  , customer_name AS customer_name
  , is_statement_sent AS is_statement_sent_boolean
  , is_on_credit_hold AS is_on_credit_hold_boolean
  , credit_limit AS credit_limit
  , standard_discount_percentage AS standard_discount_percentage
  , payment_days AS payment_days
  , account_opened_date AS account_opened_date
  , customer_category_id AS customer_category_key
  , buying_group_id AS buying_group_key
  , delivery_method_id AS delivery_method_key
  , delivery_city_id AS delivery_city_key
  , postal_city_id AS postal_city_key
  , primary_contact_person_id AS primary_contact_person_key
  , alternate_contact_person_id AS alternate_contact_person_key
  , bill_to_customer_id AS bill_to_customer_key
  FROM dim_customer__source
)

,dim_customer__cast_type AS (
  SELECT
  CAST(customer_key AS INTEGER) AS customer_key
  , CAST(customer_name AS STRING) AS customer_name
  , CAST(is_statement_sent_boolean AS BOOLEAN) AS is_statement_sent_boolean
  , CAST(is_on_credit_hold_boolean AS BOOLEAN) AS is_on_credit_hold_boolean
  , CAST(credit_limit AS FLOAT64) AS credit_limit
  , CAST(standard_discount_percentage AS FLOAT64) AS standard_discount_percentage
  , CAST(payment_days AS INTEGER) AS payment_days
  , CAST(account_opened_date AS TIMESTAMP) AS account_opened_date
  , CAST(customer_category_key AS INTEGER) AS customer_category_key
  , CAST(buying_group_key AS INTEGER) AS buying_group_key
  , CAST(delivery_method_key AS INTEGER) AS delivery_method_key
  , CAST(delivery_city_key AS INTEGER) AS delivery_city_key
  , CAST(postal_city_key AS INTEGER) AS postal_city_key
  , CAST(primary_contact_person_key AS INTEGER) AS primary_contact_person_key
  , CAST(alternate_contact_person_key AS INTEGER) AS alternate_contact_person_key
  , CAST(bill_to_customer_key AS INTEGER) AS bill_to_customer_key
  FROM dim_customer__rename
)

, dim_customer__convert AS (
  SELECT
  *
  , CASE
      WHEN dim_customer__cast_type.is_statement_sent_boolean IS TRUE THEN 'Statement Sent'
      WHEN dim_customer__cast_type.is_statement_sent_boolean IS FALSE THEN 'Not Statement Sent'
      ELSE 'Invalid' END
    AS is_statement_sent

  , CASE
      WHEN dim_customer__cast_type.is_on_credit_hold_boolean IS TRUE THEN 'On Credit Hold'
      WHEN dim_customer__cast_type.is_on_credit_hold_boolean IS FALSE THEN 'Not On Credit Hold'
      ELSE 'Invalid' END
    AS is_on_credit_hold
  FROM dim_customer__cast_type
)

, dim_customer__add_undefind_record AS (
  SELECT 
    customer_key
    , customer_name
    , is_statement_sent
    , is_on_credit_hold
    , COALESCE(credit_limit,0) AS credit_limit
    , COALESCE(standard_discount_percentage, 0) AS standard_discount_percentage
    , COALESCE(payment_days, 0) AS payment_days
    , account_opened_date
    , COALESCE(customer_category_key, 0) AS customer_category_key
    , COALESCE(buying_group_key, 0) AS buying_group_key
    , COALESCE(delivery_method_key, 0) AS delivery_method_key
    , COALESCE(delivery_city_key,0) AS delivery_city_key
    , COALESCE(postal_city_key,0) AS postal_city_key
    , COALESCE(primary_contact_person_key,0) AS primary_contact_person_key
    , COALESCE(alternate_contact_person_key,0) AS alternate_contact_person_key
    , COALESCE(bill_to_customer_key,0) AS bill_to_customer_key
  FROM dim_customer__convert

  UNION ALL
  SELECT
    0 AS customer_key
    , 'Undefined' AS customer_name
    , 'Undefined' AS is_statement_sent
    , 'Undefined' AS is_on_credit_hold
    , 0 AS credit_limit
    , 0 AS standard_discount_percentage
    , 0 AS payment_days
    , TIMESTAMP('1900-01-01') AS account_opened_date
    , 0 AS customer_category_key
    , 0 AS buying_group_key
    , 0 AS delivery_method_key
    , 0 AS delivery_city_key
    , 0 AS postal_city_key
    , 0 AS primary_contact_person_key
    , 0 AS alternate_contact_person_key
    , 0 AS bill_to_customer_key

  UNION ALL
  SELECT
    -1 AS customer_key
    , 'Invalid' AS customer_name
    , 'Invalid' AS is_statement_sent
    , 'Invalid' AS is_on_credit_hold
    , -1 AS credit_limit
    , -1 AS standard_discount_percentage
    , -1 AS payment_days
    , TIMESTAMP('9999-12-31') AS account_opened_date
    , -1 AS customer_category_key
    , -1 AS buying_group_key
    , -1 AS delivery_method_key
    , -1 AS delivery_city_key
    , -1 AS postal_city_key
    , -1 AS primary_contact_person_key
    , -1 AS alternate_contact_person_key
    , -1 AS bill_to_customer_key
)


SELECT 
  customer_key
  , customer_name
  , is_statement_sent
  , is_on_credit_hold
  , COALESCE(credit_limit,-1) AS credit_limit
  , COALESCE(standard_discount_percentage,-1) AS standard_discount_percentage
  , COALESCE(payment_days,-1) AS payment_days
  , account_opened_date
  , dim_customer__add_undefind_record.customer_category_key
  , COALESCE(dim_customer_category.customer_category_name, 'Invalid') AS customer_category_name
  , dim_customer__add_undefind_record.buying_group_key
  , COALESCE(dim_buying_group.buying_group_name, 'Invalid') AS buying_group_name
  , dim_customer__add_undefind_record.delivery_method_key
  , COALESCE(dim_delivery_method.delivery_method_name, 'Invalid') AS delivery_method_name
  , dim_customer__add_undefind_record.delivery_city_key
  , COALESCE(dim_delivery_city.delivery_city_name,'Invalid') AS delivery_city_name
  , dim_delivery_city.delivery_city_state_province_key
  , COALESCE(dim_delivery_city_state_province.delivery_city_state_province_name,'Invalid') AS delivery_city_state_province_name
  , COALESCE(dim_postal_city.postal_city_name,'Invalid') AS postal_city_name
  , dim_postal_city.postal_city_state_province_key
  , COALESCE(dim_postal_city_state_province.postal_city_state_province_name,'Invalid') AS postal_city_state_province_name
  , dim_customer__add_undefind_record.primary_contact_person_key
  , COALESCE(dim_primary_contact_person.primary_contact_person_name,'Invalid') AS primary_contact_person_name 
  , dim_customer__add_undefind_record.alternate_contact_person_key
  , COALESCE(dim_alternate_contact_person.alternate_contact_person_name,'Invalid') AS alternate_contact_person_name
  , dim_customer__add_undefind_record.bill_to_customer_key
  , COALESCE(dim_customer__add_undefind_record.customer_name,'Invalid') AS bill_to_customer_name

FROM dim_customer__add_undefind_record 
LEFT JOIN {{ref("stg_dim_customer_category_1")}} AS dim_customer_category
  ON dim_customer__add_undefind_record.customer_category_key = dim_customer_category.customer_category_key
LEFT JOIN {{ref("stg_dim_buying_group_1")}} AS dim_buying_group
  ON dim_customer__add_undefind_record.buying_group_key = dim_buying_group.buying_group_key
LEFT JOIN {{ref("stg_dim_delivery_method")}} AS dim_delivery_method
  ON dim_customer__add_undefind_record.delivery_method_key = dim_delivery_method.delivery_method_key
LEFT JOIN {{ref("stg_dim_delivery_city")}} AS dim_delivery_city
  ON dim_customer__add_undefind_record.delivery_city_key = dim_delivery_city.delivery_city_key
LEFT JOIN {{ ref("stg_dim_delivery_city_state_province") }} AS dim_delivery_city_state_province
 ON dim_delivery_city.delivery_city_state_province_key=dim_delivery_city_state_province.delivery_city_state_province_key
LEFT JOIN {{ref("stg_dim_postal_city")}} AS dim_postal_city
  ON dim_customer__add_undefind_record.postal_city_key = dim_postal_city.postal_city_key
LEFT JOIN {{ ref("stg_dim_postal_city_state_province") }} AS dim_postal_city_state_province
 ON dim_postal_city.postal_city_state_province_key=dim_postal_city_state_province.postal_city_state_province_key
LEFT JOIN {{ref("stg_dim_primary_contact_person")}} AS dim_primary_contact_person
 ON dim_customer__add_undefind_record.primary_contact_person_key=dim_primary_contact_person.primary_contact_person_key
LEFT JOIN {{ref("stg_dim_alternate_contact_person")}} AS dim_alternate_contact_person
 ON dim_customer__add_undefind_record.alternate_contact_person_key = dim_alternate_contact_person.alternate_contact_person_key