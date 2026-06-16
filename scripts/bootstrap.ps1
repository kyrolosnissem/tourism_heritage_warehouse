# Heritage Lakehouse - one-time / fresh-start bootstrap
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

Write-Host "=== Heritage Lakehouse Bootstrap ===" -ForegroundColor Cyan

Write-Host "`n[1/5] Starting Docker Compose..." -ForegroundColor Yellow
docker compose up -d
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed" }

Write-Host "`n[2/5] Waiting for MinIO init..." -ForegroundColor Yellow
Start-Sleep -Seconds 8
docker compose logs minio-init 2>&1 | Select-Object -Last 5

Write-Host "`n[3/5] Ensuring MinIO buckets..." -ForegroundColor Yellow
docker exec minio mc alias set local http://localhost:9000 minioadmin minioadmin 2>$null
docker exec minio mc mb --ignore-existing local/core local/quarantine local/checkpoints 2>&1

Write-Host "`n[4/5] Waiting for Debezium Connect..." -ForegroundColor Yellow
$maxWait = 60
$waited = 0
while ($waited -lt $maxWait) {
    try {
        $r = Invoke-WebRequest -Uri "http://localhost:8083/connectors" -UseBasicParsing -TimeoutSec 3
        if ($r.StatusCode -eq 200) { break }
    } catch { }
    Start-Sleep -Seconds 2
    $waited += 2
}
if ($waited -ge $maxWait) {
    Write-Warning "Debezium not ready after ${maxWait}s - register connector manually: sh debezium/register_connector.sh"
} else {
    Write-Host "`n[5/5] Registering Debezium connector..." -ForegroundColor Yellow
    $connectorPath = Join-Path $Root "debezium\heritage_connector.json"
    $body = Get-Content $connectorPath -Raw
    try {
        Invoke-RestMethod -Method Post -Uri "http://localhost:8083/connectors/" `
            -ContentType "application/json" -Body $body | Out-Null
        Write-Host "Connector registered." -ForegroundColor Green
    } catch {
        if ($_.Exception.Message -match "409|already exists") {
            Write-Host "Connector already exists (OK)." -ForegroundColor Green
        } else {
            Write-Warning "Connector registration failed: $($_.Exception.Message)"
        }
    }
}

Write-Host "`nCreating Kafka topic tourism.visitor_checkins (if missing)..." -ForegroundColor Yellow
docker exec kafka kafka-topics --bootstrap-server kafka:9092 `
    --create --topic tourism.visitor_checkins --partitions 1 --replication-factor 1 --if-not-exists 2>&1

Write-Host "`n=== Bootstrap complete ===" -ForegroundColor Cyan
Write-Host "Next (automated): .\scripts\start_pipeline.ps1"
Write-Host "Or manual: .\scripts\kill_stale_spark.ps1 -NonInteractive"
Write-Host "Then:    python scripts\register_trino_tables.py"
Write-Host "Then:    .\scripts\run_spark_jobs.ps1"
Write-Host "See:     docs\RUNBOOK.md"
