
  create or replace view
    "delta"."core"."stg_sites"
  security definer
  as
    -- Staging model for heritage sites
-- Casts from raw seed data and flags UNESCO sites

SELECT 
    site_id,
    site_name,
    region,
    CASE 
        WHEN LOWER(CAST(is_unesco AS VARCHAR)) = 'true' THEN TRUE
        WHEN LOWER(CAST(is_unesco AS VARCHAR)) = 'false' THEN FALSE
        ELSE NULL
    END AS is_unesco,
    site_type,
    short_description
FROM "delta"."core"."site"
  ;
