"""Nightly Delta maintenance reminders for the Heritage Lakehouse.

Uses BashOperator only (no Trino provider required). Run optimize/vacuum via Trino
as documented in docs/RUNBOOK.md, or add apache-airflow-providers-trino to Airflow.
"""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    "owner": "data-engineering",
    "depends_on_past": False,
    "start_date": datetime(2026, 1, 1),
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="heritage_lakehouse_maintenance",
    default_args=default_args,
    description="Nightly Heritage Lakehouse maintenance checklist",
    schedule_interval="0 2 * * *",
    catchup=False,
    max_active_runs=1,
    tags=["heritage", "maintenance", "delta"],
) as dag:
    maintenance_reminder = BashOperator(
        task_id="log_maintenance_sql",
        bash_command="""
echo 'Heritage Lakehouse maintenance — run in Trino (http://localhost:8080):'
echo '  ALTER TABLE delta.core.fact_gate_scans EXECUTE optimize;'
echo '  ALTER TABLE delta.core.fact_gate_scans EXECUTE vacuum(retention_period => \\'7d\\');'
echo '  ALTER TABLE delta.core.fact_visitor_checkins EXECUTE optimize;'
echo '  ALTER TABLE delta.core.fact_bookings EXECUTE optimize;'
echo 'See docs/RUNBOOK.md for full pipeline steps.'
""",
    )

    maintenance_reminder
