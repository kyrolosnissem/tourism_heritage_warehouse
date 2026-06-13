# Verify Heritage Lakehouse pipeline health
$ErrorActionPreference = "Continue"

Write-Host "=== Heritage Lakehouse Verification ===" -ForegroundColor Cyan
$ok = $true

function Test-Step($label, $scriptBlock) {
    Write-Host "`n[$label]" -ForegroundColor Yellow
    try {
        & $scriptBlock
    } catch {
        Write-Host "  FAIL: $_" -ForegroundColor Red
        $script:ok = $false
    }
}

Test-Step "Debezium connector" {
    $status = curl.exe -s http://localhost:8083/connectors/heritage-postgres-connector/status
    if ($status -match '"state":"RUNNING"') {
        Write-Host "  RUNNING" -ForegroundColor Green
    } else {
        Write-Host "  $status"
        Write-Host "  WARN: connector not RUNNING" -ForegroundColor Yellow
    }
}

Test-Step "Kafka topics" {
    $topics = docker exec kafka kafka-topics --bootstrap-server kafka:9092 --list 2>&1
    $expected = @("gate-scans", "tourism.visitor_checkins", "heritage.public.bookings")
    foreach ($t in $expected) {
        if ($topics -match [regex]::Escape($t)) {
            Write-Host "  OK: $t" -ForegroundColor Green
        } else {
            Write-Host "  MISSING: $t" -ForegroundColor Red
            $script:ok = $false
        }
    }
}

Test-Step "MinIO Delta tables" {
    $paths = @(
        "local/core/fact_gate_scans/_delta_log",
        "local/core/fact_bookings/_delta_log",
        "local/core/fact_reviews/_delta_log",
        "local/core/fact_visitor_checkins/_delta_log"
    )
    foreach ($p in $paths) {
        $out = docker exec minio mc ls $p 2>&1
        if ($LASTEXITCODE -eq 0 -and $out) {
            Write-Host "  OK: $p" -ForegroundColor Green
        } else {
            Write-Host "  EMPTY/MISSING: $p (run Spark jobs + producers)" -ForegroundColor Yellow
        }
    }
}

Test-Step "Spark cluster" {
    $j = curl.exe -s http://localhost:8082/json/ | ConvertFrom-Json
    Write-Host "  cores: used=$($j.coresused) free=$($j.coresfree)"
    foreach ($app in $j.activeapps) {
        Write-Host "  ACTIVE: $($app.id) $($app.name) cores=$($app.cores)"
    }
}

Test-Step "Trino tables (optional)" {
    $query = "SHOW TABLES FROM delta.core"
    $result = docker exec trino trino --execute $query 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host $result
    } else {
        Write-Host "  Trino CLI failed - query manually at http://localhost:8080" -ForegroundColor Yellow
        Write-Host "  SELECT COUNT(*) FROM delta.core.mart_operational_pulse;"
    }
}

Write-Host "`n=== Summary ===" -ForegroundColor Cyan
if ($ok) {
    Write-Host "Checks passed (empty Delta paths are OK before demo data flows)." -ForegroundColor Green
} else {
    Write-Host "Some checks failed - see docs/RUNBOOK.md" -ForegroundColor Red
}

Write-Host "`ndbt (after data flows):" -ForegroundColor White
Write-Host "  docker run --rm --network tourism_heritage_warehouse2_heritage-network -v `"${PWD}/dbt:/usr/app`" -w /usr/app ghcr.io/dbt-labs/dbt-trino:1.8.2 dbt run --profiles-dir ."
