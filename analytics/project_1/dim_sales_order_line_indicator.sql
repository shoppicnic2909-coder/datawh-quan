WITH dim_is_undersupply_backordered AS (
SELECT
  TRUE AS is_undersupply_backordered_boolean
 , 'Is Undersupply Backordered' AS is_undersupply_backordered

UNION ALL 
SELECT 
  FALSE AS is_undersupply_backordered_boolean
  , 'Not Undersupply Backordered' AS is_undersupply_backordered
)

SELECT CONCAT(dim_is_undersupply_backordered.is_undersupply_backordered_boolean,',',stg_dim_outer_package_type.outer_package_type_key,',',stg_dim_unit_package_type.unit_package_type_key) AS sale_order_line_indecator_key
, dim_is_undersupply_backordered.is_undersupply_backordered_boolean
, dim_is_undersupply_backordered.is_undersupply_backordered
, stg_dim_outer_package_type.outer_package_type_key
, stg_dim_outer_package_type.outer_package_type_name
, stg_dim_unit_package_type.unit_package_type_key
, stg_dim_unit_package_type.unit_package_type_name
FROM dim_is_undersupply_backordered
CROSS JOIN {{ ref("stg_dim_outer_package_type")}} AS stg_dim_outer_package_type
CROSS JOIN {{ref ("stg_dim_unit_package_type")}} AS stg_dim_unit_package_type
ORDER BY 1,3