Write-Host "Starting Docker containers..." -ForegroundColor Yellow
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

docker compose up -d
Write-Host "Waiting 20 seconds for containers to initialize..." -ForegroundColor Cyan
Start-Sleep -Seconds 20

function Test-KafkaReady {
    $result = docker exec kafka kafka-broker-api-versions --bootstrap-server kafka:9092 2>&1
    return $LASTEXITCODE -eq 0
}

function Test-TrinoReady {
    $resp = curl.exe -s -w "%{http_code}" http://localhost:8080/v1/info
    return $resp -match "200$"
}

function Test-DebeziumRunning {
    $status = curl.exe -s http://localhost:8083/connectors/heritage-postgres-connector/status 2>&1
    return $status -match '"state":"RUNNING"'
}

function Get-TrinoCount($table) {
    $result = docker exec trino trino --catalog delta --schema core --execute "SELECT COUNT(*) FROM delta.core.$table" --output-format CSV 2>$null
    if ($null -eq $result) { return -1 }
    $result = $result.Trim() -replace '"', ''
    if ($result -match "^\d+$") { return [int]$result }
    return -1
}

Write-Host "Checking Kafka readiness (max 30s)..." -ForegroundColor Yellow
$kafkaReady = $false
for ($i = 0; $i -lt 15; $i++) {
    if (Test-KafkaReady) {
        Write-Host "Kafka is ready." -ForegroundColor Green
        $kafkaReady = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $kafkaReady) {
    Write-Host "ERROR: Kafka not ready after 30s." -ForegroundColor Red
    exit 1
}

Write-Host "Waiting for Trino API (max 60s)..." -ForegroundColor Yellow
$trinoHealthy = $false
for ($i = 0; $i -lt 30; $i++) {
    if (Test-TrinoReady) {
        Write-Host "Trino ready." -ForegroundColor Green
        $trinoHealthy = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $trinoHealthy) {
    Write-Host "ERROR: Trino not responding after 60s." -ForegroundColor Red
    exit 1
}

Write-Host "Registering Debezium connector..." -ForegroundColor Yellow
try {
    $connectorStatus = curl.exe -s http://localhost:8083/connectors/heritage-postgres-connector/status 2>&1
    if ($connectorStatus -notmatch '"state":"RUNNING"') {
        curl.exe -X POST http://localhost:8083/connectors/ -H "Content-Type: application/json" -d "@debezium/heritage_connector.json" -s | Out-Null
    }
} catch {
    Write-Host "ERROR: Debezium registration failed." -ForegroundColor Red
    exit 1
}

for ($i = 0; $i -lt 15; $i++) {
    if (Test-DebeziumRunning) {
        Write-Host "Debezium connector RUNNING." -ForegroundColor Green
        break
    }
    Start-Sleep -Seconds 2
}
if (-not (Test-DebeziumRunning)) {
    Write-Host "ERROR: Debezium connector not RUNNING." -ForegroundColor Red
    exit 1
}

Write-Host "Killing stale Spark applications..." -ForegroundColor Yellow
& .\scripts\kill_stale_spark.ps1 -NonInteractive

Write-Host "Registering Trino tables..." -ForegroundColor Yellow
python .\scripts\register_trino_tables.py
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Trino table registration failed." -ForegroundColor Red
    exit 1
}

Write-Host "Generating weather data for today..." -ForegroundColor Yellow
python weather\generate_weather_seed.py --check-existing

$backgroundProcesses = @()

try {
    Write-Host "`nLaunching Spark jobs in background..." -ForegroundColor Cyan
    $sparkCommon = "--master spark://spark:7077 --packages org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4 --conf spark.sql.extensions=io.delta.sql.DeltaSparkSessionExtension --conf spark.sql.catalog.spark_catalog=org.apache.spark.sql.delta.catalog.DeltaCatalog"

    $sparkJobs = @(
        @{ Name = "Turnstile Ingestion"; Cmd = "docker exec spark /opt/spark/bin/spark-submit $sparkCommon --total-executor-cores 1 /opt/spark-apps/live_turnstile_ingestion.py" },
        @{ Name = "CDC Ingestion"; Cmd = "docker exec spark /opt/spark/bin/spark-submit $sparkCommon --total-executor-cores 2 /opt/spark-apps/cdc_ingestion.py" },
        @{ Name = "Visitor Checkins Ingestion"; Cmd = "docker exec spark /opt/spark/bin/spark-submit $sparkCommon --total-executor-cores 1 /opt/spark-apps/visitor_checkins_ingestion.py" }
    )
    foreach ($job in $sparkJobs) {
        Write-Host "Starting $($job.Name)..." -ForegroundColor White
        $p = Start-Process powershell -ArgumentList "-NoProfile", "-Command", $job.Cmd -WindowStyle Hidden -PassThru
        $backgroundProcesses += $p
    }

    Write-Host "`nLaunching Data Producers in background..." -ForegroundColor Cyan
    $producers = @(
        @{ Name = "Mock Data Generator"; Cmd = "Set-Location '$Root'; python demo\mock_data_generator.py" },
        @{ Name = "Tourism Producer"; Cmd = "Set-Location '$Root'; python demo\tourism_producer.py" },
        @{ Name = "CDC Inserter"; Cmd = "Set-Location '$Root'; python demo\cdc_inserter.py" }
    )
    foreach ($producer in $producers) {
        Write-Host "Starting $($producer.Name)..." -ForegroundColor White
        $p = Start-Process powershell -ArgumentList "-NoProfile", "-Command", $producer.Cmd -WindowStyle Hidden -PassThru
        $backgroundProcesses += $p
    }

    Write-Host "`nWaiting 60 seconds for Spark jobs to write initial data..." -ForegroundColor Yellow
    Start-Sleep -Seconds 60

    $requiredTables = @("fact_gate_scans", "fact_visitor_checkins", "fact_bookings", "fact_reviews")
    Write-Host "Polling for Delta tables..." -ForegroundColor Yellow
    $dataAvailable = $true
    foreach ($table in $requiredTables) {
        $found = $false
        for ($i = 0; $i -lt 24; $i++) {
            $count = Get-TrinoCount $table
            if ($count -gt 0) {
                Write-Host "$table populated with $count records." -ForegroundColor Green
                $found = $true
                break
            }
            Start-Sleep -Seconds 5
        }
        if (-not $found) {
            Write-Host "WARNING: No data in $table after polling." -ForegroundColor Red
            $dataAvailable = $false
        }
    }

    if (-not $dataAvailable) {
        Write-Host "WARNING: One or more fact tables are empty. Continuing with dbt anyway." -ForegroundColor Red
    }

    Write-Host "Running dbt seeds and models..." -ForegroundColor Yellow
    Push-Location dbt
    dbt seed --profiles-dir . --select hotel seasonal_patterns site fact_weather_history
    dbt run --profiles-dir .
    dbt test --profiles-dir .
    Pop-Location
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: dbt run/test failed." -ForegroundColor Red
        exit 1
    }

    Write-Host "`nPipeline LIVE. Press Ctrl+C to stop all background processes." -ForegroundColor Green
    while ($true) { Start-Sleep -Seconds 3600 }
} finally {
    if ($backgroundProcesses.Count -gt 0) {
        Write-Host "`nStopping all background processes..." -ForegroundColor Red
        foreach ($proc in $backgroundProcesses) {
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
        }
        Write-Host "Cleanup complete." -ForegroundColor Green
    }
}
