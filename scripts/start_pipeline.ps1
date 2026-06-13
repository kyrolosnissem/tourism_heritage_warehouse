Write-Host "Starting Docker containers..." -ForegroundColor Yellow
docker compose up -d
Write-Host "Waiting 20 seconds for containers to initialize..." -ForegroundColor Cyan
Start-Sleep -Seconds 20

# Wait for Kafka (port open)
Write-Host "Checking Kafka readiness (max 30s)..." -ForegroundColor Yellow
$kafkaReady = $false
for ($i = 0; $i -lt 15; $i++) {
    $resp = curl.exe -s http://localhost:29092 2>&1
    if ($LASTEXITCODE -eq 0 -or $resp -match "Empty reply from server") {
        Write-Host "Kafka is reachable." -ForegroundColor Green
        $kafkaReady = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $kafkaReady) { Write-Host "Warning: Kafka not ready, but proceeding..." -ForegroundColor Red }

# Wait for Trino API
Write-Host "Waiting for Trino API (max 60s)..." -ForegroundColor Yellow
$trinoHealthy = $false
for ($i = 0; $i -lt 30; $i++) {
    $resp = curl.exe -s -w "%{http_code}" http://localhost:8080/v1/info
    if ($resp -match "200$") {
        Write-Host "Trino ready." -ForegroundColor Green
        $trinoHealthy = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $trinoHealthy) { Write-Host "Warning: Trino not responding, but proceeding..." -ForegroundColor Red }

# Register Debezium
Write-Host "Registering Debezium connector..." -ForegroundColor Yellow
try {
    curl.exe -X POST http://localhost:8083/connectors/ -H "Content-Type: application/json" -d "@debezium/heritage_connector.json" -s
} catch {
    Write-Host "Warning: Debezium registration might have failed or connector already exists." -ForegroundColor Gray
}

# Register Trino tables
Write-Host "Registering Trino tables..." -ForegroundColor Yellow
& .\scripts\register_trino_tables.ps1

# Generate weather for today (idempotent)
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
        @{ Name = "Mock Data Generator"; Cmd = "python demo\mock_data_generator.py" },
        @{ Name = "Tourism Producer"; Cmd = "python demo\tourism_producer.py" },
        @{ Name = "CDC Inserter"; Cmd = "python demo\cdc_inserter.py" }
    )
    foreach ($producer in $producers) {
        Write-Host "Starting $($producer.Name)..." -ForegroundColor White
        $p = Start-Process powershell -ArgumentList "-NoProfile", "-Command", $producer.Cmd -WindowStyle Hidden -PassThru
        $backgroundProcesses += $p
    }

    Write-Host "`nWaiting 60 seconds for Spark jobs to write initial data..." -ForegroundColor Yellow
    Start-Sleep -Seconds 60

    # Robust polling for Delta tables (fact_gate_scans)
    Write-Host "Polling for Delta tables (fact_gate_scans)..." -ForegroundColor Yellow
    $dataAvailable = $false
    for ($i = 0; $i -lt 24; $i++) {
        $result = docker exec trino trino --catalog delta --schema core --execute "SELECT COUNT(*) FROM delta.core.fact_gate_scans" --output-format CSV 2>$null
        if ($null -ne $result) {
            $result = $result.Trim() -replace '"', ''
            if ($result -match "^\d+$") {
                $count = [int]$result
                if ($count -gt 0) {
                    Write-Host "Delta table populated with $count records." -ForegroundColor Green
                    $dataAvailable = $true
                    break
                }
            }
        }
        Write-Host "Waiting for data in Delta table... (attempt $($i+1)/24)" -ForegroundColor Gray
        Start-Sleep -Seconds 5
    }

    if (-not $dataAvailable) {
        Write-Host "Warning: No data in fact_gate_scans after 2 minutes. Proceeding with dbt anyway." -ForegroundColor Red
    }

    # Check if mart already exists
    $martExists = docker exec trino trino --catalog delta --schema core --execute "SELECT COUNT(*) FROM delta.core.mart_operational_pulse" --output-format CSV 2>$null
    if ($martExists -match "^\d+$" -and [int]$martExists -gt 0) {
        Write-Host "Mart already has data. Skipping dbt." -ForegroundColor Green
    } else {
        Write-Host "Running dbt seeds and models..." -ForegroundColor Yellow
        Push-Location dbt
        dbt seed --profiles-dir . --select hotel seasonal_patterns site fact_weather_history
        dbt run --profiles-dir .
        Pop-Location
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
