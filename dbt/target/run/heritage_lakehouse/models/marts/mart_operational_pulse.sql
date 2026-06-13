
  create or replace view
    "delta"."core"."mart_operational_pulse"
  security definer
  as
    -- Mart model: operational pulse dashboard view
-- Grain: one row per (site_id, event_hour)



WITH gate_scans_ts AS (
    SELECT
        site_id,
        scan_status,
        CAST(scan_timestamp_parsed AS TIMESTAMP) AS scan_ts
    FROM "delta"."core"."fact_gate_scans"
),

hourly_scans AS (
    SELECT
        site_id,
        DATE_TRUNC('hour', scan_ts) AS event_hour,
        COUNT(*) AS total_scans,
        SUM(CASE WHEN scan_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful_scans
    FROM gate_scans_ts
    WHERE scan_ts IS NOT NULL
    GROUP BY site_id, DATE_TRUNC('hour', scan_ts)
),

checkin_nationality_counts AS (
    SELECT
        site_id,
        checkin_date,
        nationality,
        COUNT(*) AS nationality_count
    FROM "delta"."core"."stg_visitor_checkins"
    GROUP BY site_id, checkin_date, nationality
),

top_nationality AS (
    SELECT
        site_id,
        checkin_date,
        nationality AS top_nationality
    FROM (
        SELECT
            site_id,
            checkin_date,
            nationality,
            ROW_NUMBER() OVER (
                PARTITION BY site_id, checkin_date
                ORDER BY nationality_count DESC, nationality
            ) AS rn
        FROM checkin_nationality_counts
    )
    WHERE rn = 1
),

daily_checkins AS (
    SELECT
        site_id,
        checkin_date,
        COUNT(*) AS total_checkins,
        COUNT(DISTINCT visitor_id) AS unique_visitors
    FROM "delta"."core"."stg_visitor_checkins"
    GROUP BY site_id, checkin_date
),

daily_checkins_enriched AS (
    SELECT
        dc.site_id,
        dc.checkin_date,
        dc.total_checkins,
        dc.unique_visitors,
        tn.top_nationality
    FROM daily_checkins dc
    LEFT JOIN top_nationality tn
        ON dc.site_id = tn.site_id
        AND dc.checkin_date = tn.checkin_date
),

booking_summary AS (
    SELECT
        site_id,
        COUNT(*) AS total_bookings,
        SUM(total_amount_egp) AS total_booking_revenue_egp,
        AVG(CAST(num_visitors AS DOUBLE)) AS avg_group_size
    FROM "delta"."core"."stg_bookings"
    GROUP BY site_id
),

site_sentiment AS (
    SELECT
        site_id,
        ROUND(AVG(CAST(rating AS DOUBLE)), 2) AS avg_rating,
        COUNT(*) AS total_reviews,
        ROUND(
            100.0 * SUM(CASE WHEN sentiment_tier = 'POSITIVE' THEN 1 ELSE 0 END) / COUNT(*),
            1
        ) AS positive_reviews_pct
    FROM "delta"."core"."stg_reviews"
    GROUP BY site_id
)

SELECT
    s.site_id,
    s.site_name,
    s.region,
    s.is_unesco,
    s.nearby_hotels_count,
    s.avg_hotel_stars,
    s.closest_hotel_distance_m,
    CAST(h.event_hour AS VARCHAR) AS event_hour,
    h.total_scans,
    h.successful_scans,
    (COALESCE(h.successful_scans, 0) * 500) AS hourly_revenue_egp,
    dc.total_checkins,
    dc.unique_visitors,
    dc.top_nationality,
    bs.total_bookings,
    bs.total_booking_revenue_egp,
    bs.avg_group_size,
    ss.avg_rating,
    ss.total_reviews,
    ss.positive_reviews_pct,
    w.temperature_celsius,
    w.precipitation_mm,
    w.wind_speed_kmh,
    w.humidity_percent,
    CASE
        WHEN w.temperature_celsius >= 40.0 THEN 'EXTREME HEAT'
        WHEN w.precipitation_mm > 0.0 THEN 'RAIN EVENT'
        ELSE 'NORMAL OPERATIONAL WEATHER'
    END AS climate_condition_tier

FROM "delta"."core"."dim_sites_enriched" s
LEFT JOIN hourly_scans h
    ON s.site_id = h.site_id
LEFT JOIN "delta"."core"."fact_weather_history" w
    ON s.site_id = w.site_id
    AND DATE_TRUNC('hour', CAST(h.event_hour AS TIMESTAMP)) = DATE_TRUNC('hour', CAST(w.weather_hour AS TIMESTAMP))
LEFT JOIN daily_checkins_enriched dc
    ON s.site_id = dc.site_id
    AND CAST(h.event_hour AS DATE) = dc.checkin_date
LEFT JOIN booking_summary bs
    ON s.site_id = bs.site_id
LEFT JOIN site_sentiment ss
    ON s.site_id = ss.site_id

ORDER BY h.event_hour, s.site_id
  ;
