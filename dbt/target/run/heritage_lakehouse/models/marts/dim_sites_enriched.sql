
  create or replace view
    "delta"."core"."dim_sites_enriched"
  security definer
  as
    

-- Dimension model: enriched sites with hotel aggregations
-- Aggregates hotel data to one row per site_id before joining to facts
-- Uses COALESCE to handle sites with zero hotels

WITH hotel_aggregates AS (
    SELECT 
        site_id,
        COUNT(*) AS nearby_hotels_count,
        AVG(stars) AS avg_hotel_stars,
        MIN(distance_meters) AS closest_hotel_distance_m
    FROM "delta"."core"."stg_hotels"
    WHERE site_id IS NOT NULL
    GROUP BY site_id
),

all_sites AS (
    SELECT DISTINCT 
        s.site_id,
        s.site_name,
        s.region,
        s.is_unesco,
        s.site_type,
        s.short_description
    FROM "delta"."core"."stg_sites" s
),

current_season AS (
    SELECT
        site_id,
        month_number,
        month_name,
        expected_visitors,
        peak_season_flag,
        avg_revenue_egp
    FROM "delta"."core"."seasonal_patterns"
    WHERE month_number = MONTH(CURRENT_DATE)
)

SELECT 
    s.site_id,
    s.site_name,
    s.region,
    s.is_unesco,
    s.site_type,
    s.short_description,
    COALESCE(h.nearby_hotels_count, 0) AS nearby_hotels_count,
    COALESCE(h.avg_hotel_stars, 0) AS avg_hotel_stars,
    COALESCE(h.closest_hotel_distance_m, 0) AS closest_hotel_distance_m,
    COALESCE(se.expected_visitors, 0) AS expected_visitors_current_month,
    COALESCE(se.peak_season_flag, false) AS peak_season_flag,
    COALESCE(se.avg_revenue_egp, 0) AS avg_revenue_egp_current_month,
    se.month_name AS current_season_month
FROM all_sites s
LEFT JOIN hotel_aggregates h ON s.site_id = h.site_id
LEFT JOIN current_season se ON s.site_id = se.site_id
  ;
