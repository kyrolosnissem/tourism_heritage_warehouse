from datetime import datetime, timedelta
import os
import subprocess

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'start_date': datetime(2026, 6, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}


def generate_weather():
    subprocess.run([
        'python', '/opt/airflow/weather/generate_weather_seed.py',
        '--date', datetime.now().strftime('%Y-%m-%d'),
        '--check-existing',
    ], check=True)


with DAG(
    dag_id='daily_weather_and_dbt',
    default_args=default_args,
    description='Generate daily weather and run dbt transformations',
    schedule_interval='5 0 * * *',
    catchup=False,
    tags=['weather', 'dbt'],
) as dag:
    gen_weather = PythonOperator(
        task_id='generate_weather',
        python_callable=generate_weather,
    )

    dbt_seed = BashOperator(
        task_id='dbt_seed',
        bash_command='cd /opt/airflow/dbt && dbt seed --profiles-dir . --target airflow --select fact_weather_history',
    )

    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command='cd /opt/airflow/dbt && dbt run --profiles-dir . --target airflow',
    )

    gen_weather >> dbt_seed >> dbt_run
