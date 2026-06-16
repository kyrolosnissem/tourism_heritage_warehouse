{{ config(materialized='view') }}

WITH ranked AS (
    SELECT
        CAST(event_id AS VARCHAR) AS event_id,
        CAST(site_id AS VARCHAR) AS site_id,
        CAST(event_name AS VARCHAR) AS event_name,
        CAST(event_date AS TIMESTAMP) AS event_date,
        CAST(capacity AS INTEGER) AS capacity,
        CAST(ticket_price_egp AS DOUBLE) AS ticket_price_egp,
        CAST(event_type AS VARCHAR) AS event_type,
        CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY event_id
            ORDER BY ingestion_timestamp DESC
        ) AS rn
    FROM {{ source('delta', 'dim_events') }}
)

SELECT
    event_id,
    site_id,
    event_name,
    event_date,
    capacity,
    ticket_price_egp,
    event_type,
    ingestion_timestamp,
    DATE_DIFF('day', CURRENT_DATE, CAST(event_date AS DATE)) AS days_until_event
FROM ranked
WHERE rn = 1
