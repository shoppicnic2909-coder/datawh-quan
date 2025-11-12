WITH dim_date__create AS (
SELECT
    *
  FROM
    UNNEST(GENERATE_DATE_ARRAY('2010-01-01', '2030-12-31', INTERVAL 1 DAY)) AS d 
)

,dim_date__short AS (
SELECT 
  FORMAT_DATE('%F', d) AS date
  , FORMAT_DATE('%A', d) AS day_of_week
  , FORMAT_DATE('%a',d) AS day_of_week_short
  , DATE_TRUNC(d,MONTH) AS year_month
  , FORMAT_DATE('%B', d) AS month
  , DATE_TRUNC(d,YEAR) AS year
  , EXTRACT(YEAR FROM d) AS year_number
FROM dim_date__create
)

SELECT 
*
,CASE
    WHEN dim_date__short.day_of_week_short IN ('Mon','Tue','Wed','Thu','Fri') THEN 'weekday'
    WHEN dim_date__short.day_of_week_short IN ('Sat','Sun') THEN 'weekend'
    ELSE 'Invalid' 
    END
    AS is_weekday_or_weekend
FROM dim_date__short