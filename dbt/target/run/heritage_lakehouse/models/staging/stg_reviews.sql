
  create or replace view
    "delta"."core"."stg_reviews"
  security definer
  as
    

SELECT
    CAST(review_id AS VARCHAR) AS review_id,
    CAST(site_id AS VARCHAR) AS site_id,
    CAST(rating AS INTEGER) AS rating,
    CAST(review_text AS VARCHAR) AS review_text,
    CAST(review_date AS TIMESTAMP) AS review_date,
    CAST(platform AS VARCHAR) AS platform,
    CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp,
    CASE
        WHEN CAST(rating AS INTEGER) >= 4 THEN 'POSITIVE'
        WHEN CAST(rating AS INTEGER) = 3 THEN 'NEUTRAL'
        ELSE 'NEGATIVE'
    END AS sentiment_tier
FROM "delta"."core"."fact_reviews"
  ;
