## Tourism & Heritage Analytics Warehouse

### Architecture
This project runs a streaming lakehouse architecture that combines Kafka event ingestion with Debezium CDC from PostgreSQL, processes data through Spark Structured Streaming, stores curated Delta Lake tables on MinIO, serves analytics through Trino and dbt models, visualizes outputs in Superset dashboards, and uses Airflow for recurring maintenance and orchestration tasks.

### Services & Ports
| Service | Host Port |
|---|---|
| Kafka (from host) | 29092 |
| Spark UI | 8082 |
| MinIO console | 9001 |
| Trino | 8080 |
| Airflow | 8081 |
| Superset | 8088 |
| Debezium | 8083 |
| Source Postgres | 5433 |

### Kafka Topics
- `gate-scans` -> `live_turnstile_ingestion.py` -> `fact_gate_scans`
- `tourism.visitor_checkins` -> `visitor_checkins_ingestion.py` -> `fact_visitor_checkins`
- `heritage.public.bookings` -> `cdc_ingestion.py` -> `fact_bookings`
- `heritage.public.events` -> `cdc_ingestion.py` -> `dim_events`
- `heritage.public.reviews` -> `cdc_ingestion.py` -> `fact_reviews`
- `heritage.public.visitor_logs` -> `cdc_ingestion.py` -> `fact_visitor_logs`

### Prerequisites
- Docker Desktop
- Python 3.x with dependencies: `pip install kafka-python faker`

### Quick Start
1. `docker compose up -d`
2. Wait 30 seconds
3. Register Debezium connector: `curl.exe -X POST http://localhost:8083/connectors/ -H "Content-Type: application/json" -d "@debezium/heritage_connector.json"`
4. Start Spark jobs in 3 terminals:
   - `docker exec spark /opt/spark/bin/spark-submit --master spark://spark:7077 --total-executor-cores 1 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 /opt/spark-apps/live_turnstile_ingestion.py`
   - `docker exec spark /opt/spark/bin/spark-submit --master spark://spark:7077 --total-executor-cores 2 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 /opt/spark-apps/cdc_ingestion.py`
   - `docker exec spark /opt/spark/bin/spark-submit --master spark://spark:7077 --total-executor-cores 1 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 /opt/spark-apps/visitor_checkins_ingestion.py`
5. Start producers in 2 terminals:
   - `python demo\mock_data_generator.py`
   - `python demo\tourism_producer.py`
6. Run dbt:
   - `cd dbt`
   - `dbt seed --profiles-dir .`
   - `dbt run --profiles-dir .`

### dbt Models
- `stg_sites`
- `stg_hotels`
- `stg_bookings`
- `stg_reviews`
- `stg_events`
- `stg_visitor_checkins`
- `dim_sites_enriched`
- `mart_operational_pulse`

### Notes
- Spark ivy cache is persisted via Docker volume, so JARs are downloaded once.
- Kill stale Spark apps before restart: `scripts\kill_stale_spark.ps1`
- Full setup details: `docs\RUNBOOK.md`
