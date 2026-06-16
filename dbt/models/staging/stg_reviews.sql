{{ config(materialized='view') }}

WITH ranked AS (
    SELECT
        CAST(review_id AS VARCHAR) AS review_id,
        CAST(site_id AS VARCHAR) AS site_id,
        CAST(rating AS INTEGER) AS rating,
        CAST(review_text AS VARCHAR) AS review_text,
        CAST(review_date AS TIMESTAMP) AS review_date,
        CAST(platform AS VARCHAR) AS platform,
        CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY review_id
            ORDER BY ingestion_timestamp DESC
        ) AS rn
    FROM {{ source('delta', 'fact_reviews') }}
)

SELECT
    review_id,
    site_id,
    rating,
    review_text,
    review_date,
    platform,
    ingestion_timestamp,
    CASE
        WHEN rating >= 4 THEN 'POSITIVE'
        WHEN rating = 3 THEN 'NEUTRAL'
        ELSE 'NEGATIVE'
    END AS sentiment_tier
FROM ranked
WHERE rn = 1
