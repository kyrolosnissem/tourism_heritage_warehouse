"""Nightly Delta maintenance for the Heritage Lakehouse."""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.python import PythonOperator

default_args = {
    "owner": "data-engineering",
    "depends_on_past": False,
    "start_date": datetime(2026, 1, 1),
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

TABLES = [
    "fact_gate_scans",
    "fact_visitor_checkins",
    "fact_bookings",
    "fact_reviews",
]


def run_delta_maintenance():
    from trino.dbapi import connect

    conn = connect(
        host="trino",
        port=8080,
        user="airflow",
        catalog="delta",
        schema="core",
        http_scheme="http",
    )
    cur = conn.cursor()
    for table in TABLES:
        cur.execute(f"ALTER TABLE delta.core.{table} EXECUTE optimize")
        cur.execute(f"ALTER TABLE delta.core.{table} EXECUTE vacuum(retention_period => '7d')")
        print(f"Maintained delta.core.{table}")
    conn.close()


with DAG(
    dag_id="heritage_lakehouse_maintenance",
    default_args=default_args,
    description="Nightly Heritage Lakehouse Delta optimize and vacuum",
    schedule_interval="0 2 * * *",
    catchup=False,
    max_active_runs=1,
    tags=["heritage", "maintenance", "delta"],
) as dag:
    delta_maintenance = PythonOperator(
        task_id="optimize_and_vacuum_delta_tables",
        python_callable=run_delta_maintenance,
    )

    delta_maintenance
