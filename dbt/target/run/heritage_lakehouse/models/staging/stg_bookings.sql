
  create or replace view
    "delta"."core"."stg_bookings"
  security definer
  as
    

SELECT
    CAST(booking_id AS VARCHAR) AS booking_id,
    CAST(site_id AS VARCHAR) AS site_id,
    CAST(visitor_name AS VARCHAR) AS visitor_name,
    CAST(booking_date AS TIMESTAMP) AS booking_date,
    CAST(num_visitors AS INTEGER) AS num_visitors,
    CAST(total_amount_egp AS DOUBLE) AS total_amount_egp,
    CAST(status AS VARCHAR) AS status,
    YEAR(CAST(booking_date AS TIMESTAMP)) AS booking_year,
    MONTH(CAST(booking_date AS TIMESTAMP)) AS booking_month,
    DAY_OF_WEEK(CAST(booking_date AS TIMESTAMP)) AS booking_day_of_week,
    CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp
FROM "delta"."core"."fact_bookings"
WHERE status IN ('CONFIRMED', 'PENDING')
  ;
