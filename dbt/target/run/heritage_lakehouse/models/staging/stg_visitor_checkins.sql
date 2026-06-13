
  create or replace view
    "delta"."core"."stg_visitor_checkins"
  security definer
  as
    

SELECT
    CAST(checkin_id AS VARCHAR) AS checkin_id,
    CAST(site_id AS VARCHAR) AS site_id,
    CAST(visitor_id AS VARCHAR) AS visitor_id,
    CAST(checkin_timestamp_parsed AS TIMESTAMP) AS checkin_timestamp,
    CAST(nationality AS VARCHAR) AS nationality,
    CAST(group_size AS INTEGER) AS group_size,
    CAST(entry_type AS VARCHAR) AS entry_type,
    HOUR(CAST(checkin_timestamp_parsed AS TIMESTAMP)) AS checkin_hour,
    CAST(DATE_TRUNC('day', CAST(checkin_timestamp_parsed AS TIMESTAMP)) AS DATE) AS checkin_date,
    CAST(ingestion_timestamp AS TIMESTAMP) AS ingestion_timestamp
FROM "delta"."core"."fact_visitor_checkins"
  ;
