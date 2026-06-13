# Heritage Lakehouse — End-to-End Runbook

Complete steps to run the Tourism & Heritage Analytics Warehouse demo from a clean start.

## Prerequisites

- Docker Desktop running
- Python 3.10+ on the host (`pip install kafka-python dbt-trino`)
- PowerShell (Windows) or adapt commands for bash

## Architecture (data paths)

| Source | Kafka topic | Spark job | Delta table |
|--------|-------------|-----------|-------------|
| Turnstile scanners | `gate-scans` | `live_turnstile_ingestion.py` | `core/fact_gate_scans` |
| Visitor kiosks | `tourism.visitor_checkins` | `visitor_checkins_ingestion.py` | `core/fact_visitor_checkins` |
| OLTP Postgres (CDC) | `heritage.public.*` | `cdc_ingestion.py` | `fact_bookings`, `dim_events`, `fact_reviews`, `fact_visitor_logs` |

**Spark core budget (4-core worker):** turnstile=1, visitor=1, CDC=2. Kill stale apps before submitting.

---

## Step 1 — Start infrastructure

From the project root:

```powershell
cd c:\tourism_heritage_warehouse2
docker compose up -d
```

Wait until `minio-init` completes (creates `core`, `quarantine`, `checkpoints` buckets).

```powershell
docker compose logs minio-init
```

**Services**

| Service | URL |
|---------|-----|
| Kafka (host) | `localhost:29092` |
| MinIO API / Console | `localhost:9000` / `http://localhost:9001` |
| Trino | `http://localhost:8080` |
| Spark Master UI | `http://localhost:8082` |
| Debezium Connect | `http://localhost:8083` |
| Airflow | `http://localhost:8081` (admin/admin) |
| Superset | `http://localhost:8088` (admin/admin) |
| Source Postgres | `localhost:5433` (heritage/heritage) |

Or run the bootstrap script:

```powershell
.\scripts\bootstrap.ps1
```

---

## Step 2 — Register Debezium connector

First time only (or after wiping `source_postgres_data` volume):

```powershell
# Git Bash / WSL
sh debezium/register_connector.sh
```

Verify:

```powershell
curl.exe http://localhost:8083/connectors/heritage-postgres-connector/status
```

Expect `"state":"RUNNING"`.

---

## Step 3 — Free Spark worker cores

**Important:** Only one long-running turnstile job should hold cores. Kill stale apps:

```powershell
.\scripts\kill_stale_spark.ps1
```

Or manually:

```powershell
curl.exe http://localhost:8082/json/
# Kill any RUNNING TurnstileIngestion or duplicate apps:
curl.exe -X POST http://localhost:8082/app/kill/ -d "id=APP_ID&terminate=true"
```

Confirm free cores:

```powershell
curl.exe http://localhost:8082/json/ | findstr "coresfree coresused"
```

---

## Step 4 — Submit Spark streaming jobs

Open **three separate terminals** (jobs run until Ctrl+C), or use:

```powershell
.\scripts\run_spark_jobs.ps1
```

Manual commands (core limits):

**Terminal A — Turnstile (1 core)**

```powershell
docker exec spark /opt/spark/bin/spark-submit --master spark://spark:7077 --total-executor-cores 1 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 /opt/spark-apps/live_turnstile_ingestion.py
```

**Terminal B — CDC (2 cores)**

```powershell
docker exec spark /opt/spark/bin/spark-submit --master spark://spark:7077 --total-executor-cores 2 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 /opt/spark-apps/cdc_ingestion.py
```

**Terminal C — Visitor checkins (1 core)**

```powershell
docker exec spark /opt/spark/bin/spark-submit --master spark://spark:7077 --total-executor-cores 1 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 /opt/spark-apps/visitor_checkins_ingestion.py
```

---

## Step 5 — Run demo producers (host)

```powershell
pip install kafka-python
```

**Terminal D — Gate scans (30s demo + backlog + quarantine test)**

```powershell
cd c:\tourism_heritage_warehouse2
python demo\mock_data_generator.py
```

**Terminal E — Tourism producer (continuous, 2s interval)**

```powershell
python demo\tourism_producer.py
```

**Trigger CDC events** (optional — seed data already in Postgres; new changes propagate):

```powershell
docker exec -it source-postgres psql -U heritage -d heritage_source -c "INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_001', 'Demo Visitor', NOW(), 2, 500.00, 'CONFIRMED');"
```

Wait 30–60 seconds for micro-batches (15s turnstile/checkins, 30s CDC).

---

## Step 6 — Verify ingestion

```powershell
.\scripts\verify.ps1
```

Manual checks:

```powershell
docker exec minio mc ls local/core/fact_gate_scans/_delta_log/
docker exec minio mc ls local/core/fact_bookings/_delta_log/
docker exec minio mc ls local/core/fact_visitor_checkins/_delta_log/
```

Trino (browser or CLI):

```sql
SHOW TABLES FROM delta.core;
SELECT COUNT(*) FROM delta.core.fact_gate_scans;
SELECT COUNT(*) FROM delta.core.fact_bookings;
SELECT COUNT(*) FROM delta.core.fact_visitor_checkins;
```

---

## Step 7 — dbt seed and run

`dbt/profiles.yml` uses host `trino` (Docker DNS). From the **host**, use a one-off container on the same network:

```powershell
docker run --rm --network tourism_heritage_warehouse2_heritage-network -v "${PWD}/dbt:/usr/app" -w /usr/app ghcr.io/dbt-labs/dbt-trino:1.8.2 dbt seed --profiles-dir .
docker run --rm --network tourism_heritage_warehouse2_heritage-network -v "${PWD}/dbt:/usr/app" -w /usr/app ghcr.io/dbt-labs/dbt-trino:1.8.2 dbt run --profiles-dir .
docker run --rm --network tourism_heritage_warehouse2_heritage-network -v "${PWD}/dbt:/usr/app" -w /usr/app ghcr.io/dbt-labs/dbt-trino:1.8.2 dbt test --profiles-dir .
```

If your compose network name differs:

```powershell
docker network ls | findstr heritage
```

**Alternative — host dbt with localhost Trino**

Create `dbt/profiles.local.yml` or override:

```yaml
# use host: localhost, port: 8080
```

```powershell
cd dbt
$env:DBT_PROFILES_DIR = "."
dbt seed --profile heritage_lakehouse
dbt run
dbt test
```

Mart verification:

```sql
SELECT COUNT(*) FROM delta.core.mart_operational_pulse;
SELECT site_id, event_hour, total_scans, total_checkins, total_bookings
FROM delta.core.mart_operational_pulse
ORDER BY event_hour DESC
LIMIT 10;
```

---

## Step 8 — Superset dashboard

1. Open http://localhost:8088 (admin/admin).
2. **Data → Databases → + Database**
   - SQLAlchemy URI: `trino://admin@trino:8080/delta`
   - Or use the Trino driver and host `trino`, port `8080`, catalog `delta`, schema `core`.
3. Add datasets: `mart_operational_pulse`, `dim_sites_enriched`.
4. Build charts: hourly scans, booking revenue, avg rating by site, climate tier.

---

## Step 9 — Airflow maintenance DAG

DAG id: `heritage_lakehouse_maintenance` (logs Trino maintenance SQL daily).

Optional Trino connection in Airflow UI (Admin → Connections):

| Field | Value |
|-------|-------|
| Conn Id | `heritage_lakehouse` |
| Conn Type | Trino |
| Host | `trino` |
| Port | `8080` |
| Schema | `core` |

Enable the DAG at http://localhost:8081.

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Initial job has not accepted any resources` | Kill old Spark apps (`kill_stale_spark.ps1`); cap cores per job |
| `UnknownTopicOrPartitionException` for tourism.visitor_checkins | `bootstrap.ps1` or `kafka-topics --create --topic tourism.visitor_checkins` |
| CDC connector FAILED | Ensure `source-postgres` is fresh with `init.sql`; check `wal_level=logical` |
| dbt cannot connect to Trino | Use `docker run ... --network` or `host: localhost` in profile |
| Empty mart | Run producers + Spark jobs first; then `dbt run` |
| Debezium publication error on restart | Drop volume: `docker volume rm tourism_heritage_warehouse2_source_postgres_data` |

---

## Quick demo order (checklist)

1. `docker compose up -d`
2. `.\scripts\bootstrap.ps1`
3. `.\scripts\kill_stale_spark.ps1`
4. Start 3 Spark jobs (or `run_spark_jobs.ps1`)
5. `python demo\mock_data_generator.py` + `python demo\tourism_producer.py`
6. Wait 60s → `.\scripts\verify.ps1`
7. dbt seed + run (docker one-liners above)
8. Query `mart_operational_pulse` in Trino / Superset
