docker exec trino trino --execute "CREATE SCHEMA IF NOT EXISTS delta.core;"

docker exec trino trino --catalog delta --schema core --execute "SET SESSION delta.legacy_create_table_with_existing_location_enabled = true; CREATE TABLE IF NOT EXISTS delta.core.fact_gate_scans (ticket_barcode VARCHAR, site_id VARCHAR, scan_timestamp VARCHAR, scan_status VARCHAR, device_id VARCHAR, scan_timestamp_parsed TIMESTAMP WITH TIME ZONE, ingestion_timestamp TIMESTAMP WITH TIME ZONE) WITH (location = 's3a://core/fact_gate_scans');"

docker exec trino trino --catalog delta --schema core --execute "SET SESSION delta.legacy_create_table_with_existing_location_enabled = true; CREATE TABLE IF NOT EXISTS delta.core.fact_visitor_checkins (checkin_id VARCHAR, site_id VARCHAR, visitor_id VARCHAR, checkin_timestamp VARCHAR, nationality VARCHAR, group_size INTEGER, entry_type VARCHAR, checkin_timestamp_parsed TIMESTAMP WITH TIME ZONE, ingestion_timestamp TIMESTAMP WITH TIME ZONE) WITH (location = 's3a://core/fact_visitor_checkins');"

docker exec trino trino --catalog delta --schema core --execute "SET SESSION delta.legacy_create_table_with_existing_location_enabled = true; CREATE TABLE IF NOT EXISTS delta.core.fact_bookings (booking_id BIGINT, site_id VARCHAR, visitor_name VARCHAR, booking_date TIMESTAMP WITH TIME ZONE, num_visitors INTEGER, total_amount_egp DOUBLE, status VARCHAR, ingestion_timestamp TIMESTAMP WITH TIME ZONE) WITH (location = 's3a://core/fact_bookings');"

docker exec trino trino --catalog delta --schema core --execute "SET SESSION delta.legacy_create_table_with_existing_location_enabled = true; CREATE TABLE IF NOT EXISTS delta.core.fact_reviews (review_id BIGINT, site_id VARCHAR, rating INTEGER, review_text VARCHAR, review_date TIMESTAMP WITH TIME ZONE, platform VARCHAR, ingestion_timestamp TIMESTAMP WITH TIME ZONE) WITH (location = 's3a://core/fact_reviews');"

docker exec trino trino --catalog delta --schema core --execute "SET SESSION delta.legacy_create_table_with_existing_location_enabled = true; CREATE TABLE IF NOT EXISTS delta.core.dim_events (event_id BIGINT, site_id VARCHAR, event_name VARCHAR, event_date TIMESTAMP WITH TIME ZONE, capacity INTEGER, ticket_price_egp DOUBLE, event_type VARCHAR, ingestion_timestamp TIMESTAMP WITH TIME ZONE) WITH (location = 's3a://core/dim_events');"

Write-Host "All Trino tables registered successfully." -ForegroundColor Green
