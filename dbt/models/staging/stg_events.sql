{{ config(materialized='view') }}

SELECT
    CAST(event_id AS VARCHAR) AS event_id,
    CAST(site_id AS VARCHAR) AS site_id,
    CAST(event_name AS VARCHAR) AS event_name,
    CAST(event_date AS TIMESTAMP) AS event_date,
    CAST(capacity AS INTEGER) AS capacity,
    CAST(ticket_price_egp AS DOUBLE) AS ticket_price_egp,
    CAST(event_type AS VARCHAR) AS event_type,
    CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp,
    DATE_DIFF('day', CURRENT_DATE, CAST(event_date AS DATE)) AS days_until_event
FROM {{ source('delta', 'dim_events') }}
