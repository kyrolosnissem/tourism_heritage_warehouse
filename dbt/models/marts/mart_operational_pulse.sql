-- Mart model: operational pulse dashboard view
-- Grain: one row per (site_id, event_hour) for hours with gate scan activity

{{ config(materialized='view') }}

WITH gate_scans_ts AS (
    SELECT
        site_id,
        scan_status,
        CAST(scan_timestamp_parsed AS TIMESTAMP) AS scan_ts
    FROM {{ source('delta', 'fact_gate_scans') }}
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
    FROM {{ ref('stg_visitor_checkins') }}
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
    FROM {{ ref('stg_visitor_checkins') }}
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
        COUNT(*) AS total_bookings_all_time,
        SUM(total_amount_egp) AS total_booking_revenue_egp_all_time,
        AVG(CAST(num_visitors AS DOUBLE)) AS avg_group_size_all_time
    FROM {{ ref('stg_bookings') }}
    GROUP BY site_id
),

site_sentiment AS (
    SELECT
        site_id,
        ROUND(AVG(CAST(rating AS DOUBLE)), 2) AS avg_rating_all_time,
        COUNT(*) AS total_reviews_all_time,
        ROUND(
            100.0 * SUM(CASE WHEN sentiment_tier = 'POSITIVE' THEN 1 ELSE 0 END) / COUNT(*),
            1
        ) AS positive_reviews_pct_all_time
    FROM {{ ref('stg_reviews') }}
    GROUP BY site_id
),

site_events AS (
    SELECT
        site_id,
        COUNT(CASE WHEN CAST(event_date AS DATE) >= CURRENT_DATE THEN 1 END) AS upcoming_events_count,
        MIN(CASE WHEN CAST(event_date AS DATE) >= CURRENT_DATE THEN CAST(event_date AS DATE) END) AS next_event_date
    FROM {{ ref('stg_events') }}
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
    s.expected_visitors_current_month,
    s.peak_season_flag,
    s.avg_revenue_egp_current_month,
    CAST(h.event_hour AS VARCHAR) AS event_hour,
    h.total_scans,
    h.successful_scans,
    (COALESCE(h.successful_scans, 0) * 500) AS estimated_hourly_ticket_revenue_egp,
    dc.total_checkins AS total_checkins_today,
    dc.unique_visitors AS unique_visitors_today,
    dc.top_nationality AS top_nationality_today,
    bs.total_bookings_all_time,
    bs.total_booking_revenue_egp_all_time,
    bs.avg_group_size_all_time,
    ss.avg_rating_all_time,
    ss.total_reviews_all_time,
    ss.positive_reviews_pct_all_time,
    se.upcoming_events_count,
    CAST(se.next_event_date AS VARCHAR) AS next_event_date,
    w.temperature_celsius,
    w.precipitation_mm,
    w.wind_speed_kmh,
    w.humidity_percent,
    CASE
        WHEN w.temperature_celsius >= 40.0 THEN 'EXTREME HEAT'
        WHEN w.precipitation_mm > 0.0 THEN 'RAIN EVENT'
        ELSE 'NORMAL OPERATIONAL WEATHER'
    END AS climate_condition_tier

FROM hourly_scans h
INNER JOIN {{ ref('dim_sites_enriched') }} s
    ON h.site_id = s.site_id
LEFT JOIN {{ source('raw', 'fact_weather_history') }} w
    ON h.site_id = w.site_id
    AND DATE_TRUNC('hour', CAST(h.event_hour AS TIMESTAMP)) = DATE_TRUNC('hour', CAST(w.weather_hour AS TIMESTAMP))
LEFT JOIN daily_checkins_enriched dc
    ON h.site_id = dc.site_id
    AND CAST(h.event_hour AS DATE) = dc.checkin_date
LEFT JOIN booking_summary bs
    ON h.site_id = bs.site_id
LEFT JOIN site_sentiment ss
    ON h.site_id = ss.site_id
LEFT JOIN site_events se
    ON h.site_id = se.site_id

ORDER BY h.event_hour, s.site_id
