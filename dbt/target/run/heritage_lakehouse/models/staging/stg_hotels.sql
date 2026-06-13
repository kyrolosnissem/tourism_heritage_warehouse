
  create or replace view
    "delta"."core"."stg_hotels"
  security definer
  as
    -- Staging model for hotels
-- Casts from raw seed data

SELECT 
    hotel_id,
    site_id,
    hotel_name,
    CAST(stars AS INTEGER) AS stars,
    CAST(distance_meters AS INTEGER) AS distance_meters,
    profile_snippet
FROM "delta"."core"."hotel"
  ;
