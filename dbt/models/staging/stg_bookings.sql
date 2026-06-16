{{ config(materialized='view') }}

WITH ranked AS (
    SELECT
        CAST(booking_id AS VARCHAR) AS booking_id,
        CAST(site_id AS VARCHAR) AS site_id,
        CAST(visitor_name AS VARCHAR) AS visitor_name,
        CAST(booking_date AS TIMESTAMP) AS booking_date,
        CAST(num_visitors AS INTEGER) AS num_visitors,
        CAST(total_amount_egp AS DOUBLE) AS total_amount_egp,
        CAST(status AS VARCHAR) AS status,
        CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY booking_id
            ORDER BY ingestion_timestamp DESC
        ) AS rn
    FROM {{ source('delta', 'fact_bookings') }}
    WHERE status IN ('CONFIRMED', 'PENDING')
)

SELECT
    booking_id,
    site_id,
    visitor_name,
    booking_date,
    num_visitors,
    total_amount_egp,
    status,
    YEAR(booking_date) AS booking_year,
    MONTH(booking_date) AS booking_month,
    DAY_OF_WEEK(booking_date) AS booking_day_of_week,
    ingestion_timestamp
FROM ranked
WHERE rn = 1
