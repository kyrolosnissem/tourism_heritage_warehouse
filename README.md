# Tourism & Heritage Analytics Warehouse

A real-time streaming lakehouse architecture for tracking visitor demographics, site occupancy, and heritage maintenance operations.

## 🏗️ Architecture Overview

This project implements a **Medallion Architecture** using a modern data stack. It combines real-time event streaming with Change Data Capture (CDC) to build a unified analytics platform.

```mermaid
graph TD
    subgraph Sources
        PS[PostgreSQL OLTP] -->|CDC| DBZ[Debezium]
        GS[Gate Scanners] -->|Events| KFK[Kafka]
        VK[Visitor Kiosks] -->|Events| KFK
    end

    subgraph Ingestion
        DBZ --> KFK
        KFK -->|Structured Streaming| SPK[Apache Spark]
    end

    subgraph Storage
        SPK -->|Delta Lake| MIN[MinIO S3]
    end

    subgraph Transformation
        MIN -->|Serving| TRN[Trino SQL]
        TRN -->|Models| DBT[dbt]
    end

    subgraph Orchestration
        AFW[Airflow] -->|Maintenance| MIN
        AFW -->|Scheduled Jobs| DBT
    end
```

## 🛠️ Technology Stack

*   **Streaming**: Kafka, Debezium
*   **Processing**: Apache Spark (Structured Streaming)
*   **Storage**: Delta Lake, MinIO (S3-compatible)
*   **Serving**: Trino
*   **Transformation**: dbt (Trino adapter)
*   **Orchestration**: Apache Airflow
*   **Database**: PostgreSQL 15

## 🌊 Data Flow

1.  **Gate Scans**: Simulated turnstile events are pushed to the `gate-scans` Kafka topic.
2.  **Visitor Checkins**: Kiosk data is pushed to `tourism.visitor_checkins`.
3.  **CDC**: Debezium monitors the PostgreSQL `heritage_source` database, streaming table changes (`bookings`, `events`, `reviews`) to Kafka.
4.  **Ingestion**: Spark Structured Streaming jobs consume from Kafka, perform schema validation, and write to **Delta Lake** tables on MinIO.
5.  **Serving Layer**: Trino maps the Delta Lake files to SQL tables.
6.  **Marts**: dbt runs transformations on Trino to create enriched dimensions and the `mart_operational_pulse` table for BI consumption.

## 📂 Project Structure

```text
├── airflow/            # Airflow DAGs for maintenance and batch jobs
├── dbt/                # dbt models, seeds, and tests
├── debezium/           # Connector configurations
├── demo/               # Mock data producers (Python)
├── postgres/           # Database initialization scripts
├── scripts/            # Bootstrap and utility scripts
├── spark/              # Spark Structured Streaming jobs
├── weather/            # Historical weather data generators
└── docker-compose.yml  # Infrastructure orchestration
```

## 🚀 Getting Started

### Prerequisites
*   Docker Desktop
*   Python 3.10+
*   `pip install kafka-python faker trino dbt-trino psycopg2-binary`

### One-Command Setup
The project includes an automated pipeline script:

```powershell
.\scripts\bootstrap.ps1      # Initialize infrastructure
.\scripts\start_pipeline.ps1   # Start streaming jobs & producers
```

## 📊 Monitoring & Verification

| Service | URL | Credentials |
| :--- | :--- | :--- |
| **Spark Master** | `http://localhost:8082` | - |
| **MinIO Console** | `http://localhost:9001` | `minioadmin` / `minioadmin` |
| **Trino** | `http://localhost:8080` | - |
| **Airflow** | `http://localhost:8081` | `admin` / `admin` |

### Sample Query (Trino)
```sql
SELECT site_id, event_hour, total_scans 
FROM delta.core.mart_operational_pulse 
ORDER BY event_hour DESC 
LIMIT 10;
```

## 🧪 dbt Models & Testing

The project includes 8 dbt models and 15 data quality tests. To run them manually:
```bash
cd dbt
dbt seed --profiles-dir .
dbt run --profiles-dir .
dbt test --profiles-dir .
```

## 💡 Challenges & Solutions

*   **Spark Dependency Conflicts**: Downloading large JARs (AWS SDK, Delta) in parallel often caused timeouts. **Solution**: Sequential job submission in the bootstrap script to ensure the local Ivy cache is populated correctly.
*   **Trino Delta Mapping**: Dynamic schema changes in streaming sources. **Solution**: Used Trino's `delta` catalog with explicit registration scripts for robust table discovery.

## 🔮 Future Improvements
*   Implement a proper Schema Registry (Confluent or Apicurio).
*   Add Superset dashboards for visual analytics.
*   Containerize the dbt and producer scripts for a pure Docker environment.
