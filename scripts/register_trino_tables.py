#!/usr/bin/env python3
"""Register Delta Lake table locations in Trino. Works from host or Airflow container."""
import os
import sys

from trino.dbapi import connect

TRINO_HOST = os.environ.get("TRINO_HOST", "localhost")
TRINO_PORT = int(os.environ.get("TRINO_PORT", "8080"))
TRINO_USER = os.environ.get("TRINO_USER", "register_script")

LEGACY = "SET SESSION delta.legacy_create_table_with_existing_location_enabled = true"

TABLES = [
    (
        "fact_gate_scans",
        "s3a://core/fact_gate_scans",
        "(ticket_barcode VARCHAR, site_id VARCHAR, scan_timestamp VARCHAR, scan_status VARCHAR, "
        "device_id VARCHAR, scan_timestamp_parsed TIMESTAMP WITH TIME ZONE, "
        "ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
    (
        "fact_visitor_checkins",
        "s3a://core/fact_visitor_checkins",
        "(checkin_id VARCHAR, site_id VARCHAR, visitor_id VARCHAR, checkin_timestamp VARCHAR, "
        "nationality VARCHAR, group_size INTEGER, entry_type VARCHAR, "
        "checkin_timestamp_parsed TIMESTAMP WITH TIME ZONE, ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
    (
        "fact_bookings",
        "s3a://core/fact_bookings",
        "(booking_id BIGINT, site_id VARCHAR, visitor_name VARCHAR, booking_date TIMESTAMP WITH TIME ZONE, "
        "num_visitors INTEGER, total_amount_egp DOUBLE, status VARCHAR, ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
    (
        "fact_reviews",
        "s3a://core/fact_reviews",
        "(review_id BIGINT, site_id VARCHAR, rating INTEGER, review_text VARCHAR, "
        "review_date TIMESTAMP WITH TIME ZONE, platform VARCHAR, ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
    (
        "dim_events",
        "s3a://core/dim_events",
        "(event_id BIGINT, site_id VARCHAR, event_name VARCHAR, event_date TIMESTAMP WITH TIME ZONE, "
        "capacity INTEGER, ticket_price_egp DOUBLE, event_type VARCHAR, ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
    (
        "bad_scans",
        "s3a://quarantine/bad_scans",
        "(ticket_barcode VARCHAR, site_id VARCHAR, scan_timestamp VARCHAR, scan_status VARCHAR, "
        "device_id VARCHAR, scan_timestamp_parsed TIMESTAMP WITH TIME ZONE, ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
    (
        "bad_checkins",
        "s3a://quarantine/bad_checkins",
        "(checkin_id VARCHAR, site_id VARCHAR, visitor_id VARCHAR, checkin_timestamp VARCHAR, "
        "nationality VARCHAR, group_size INTEGER, entry_type VARCHAR, "
        "checkin_timestamp_parsed TIMESTAMP WITH TIME ZONE, ingestion_timestamp TIMESTAMP WITH TIME ZONE)",
    ),
]


def main() -> int:
    conn = connect(
        host=TRINO_HOST,
        port=TRINO_PORT,
        user=TRINO_USER,
        catalog="delta",
        schema="core",
        http_scheme="http",
    )
    cur = conn.cursor()
    cur.execute("CREATE SCHEMA IF NOT EXISTS delta.core")
    for name, location, columns in TABLES:
        cur.execute(LEGACY)
        cur.execute(
            f"CREATE TABLE IF NOT EXISTS delta.core.{name} {columns} "
            f"WITH (location = '{location}')"
        )
        print(f"Registered delta.core.{name}")
    conn.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
