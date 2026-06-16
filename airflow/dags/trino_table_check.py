from datetime import datetime, timedelta
import os
import subprocess

from airflow import DAG
from airflow.operators.python import PythonOperator

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'start_date': datetime(2026, 6, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 0,
}


def check_and_register():
    env = os.environ.copy()
    env['TRINO_HOST'] = 'trino'
    env['TRINO_USER'] = 'airflow'

    from trino.dbapi import connect

    conn = connect(
        host='trino',
        port=8080,
        user='airflow',
        catalog='delta',
        schema='core',
        http_scheme='http',
    )
    cur = conn.cursor()
    cur.execute("SHOW TABLES LIKE 'fact_gate_scans'")
    rows = cur.fetchall()
    conn.close()

    if not rows:
        subprocess.run(
            ['python', '/opt/airflow/scripts/register_trino_tables.py'],
            check=True,
            env=env,
        )


with DAG(
    dag_id='trino_table_check',
    default_args=default_args,
    description='Check and re-register Trino tables if missing',
    schedule_interval='*/30 * * * *',
    catchup=False,
    tags=['trino', 'maintenance'],
) as dag:
    check_tables = PythonOperator(
        task_id='check_and_register_trino_tables',
        python_callable=check_and_register,
    )
