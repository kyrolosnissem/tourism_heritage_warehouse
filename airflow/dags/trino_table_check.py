from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
import subprocess
import requests

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'start_date': datetime(2026, 6, 1),
    'email_on_failure': False,
    "email_on_retry": False,
    'retries': 0,
}

def check_and_register():
    # Check if fact_gate_scans exists
    result = subprocess.run([
        'docker', 'exec', 'trino', 'trino',
        '--catalog', 'delta', '--schema', 'core',
        '--execute', 'SHOW TABLES LIKE "fact_gate_scans"'
    ], capture_output=True, text=True)
    if 'fact_gate_scans' not in result.stdout:
        # Re-run registration script
        subprocess.run(['powershell', '-File', '/opt/airflow/scripts/register_trino_tables.ps1'], check=True)

with DAG(
    dag_id='trino_table_check',
    default_args=default_args,
    description='Check and re-register Trino tables if missing',
    schedule_interval='*/30 * * * *',  # every 30 minutes
    catchup=False,
    tags=['trino', 'maintenance'],
) as dag:
    check_tables = PythonOperator(
        task_id='check_and_register_trino_tables',
        python_callable=check_and_register,
    )
