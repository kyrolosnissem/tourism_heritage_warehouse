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
        $script:ok = $false
    }
}

Test-Step "Kafka broker" {
    docker exec kafka kafka-broker-api-versions --bootstrap-server kafka:9092 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  OK: Kafka broker reachable" -ForegroundColor Green
    } else {
        Write-Host "  FAIL: Kafka broker not reachable" -ForegroundColor Red
        $script:ok = $false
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

Test-Step "Quarantine tables" {
    $paths = @(
        "local/quarantine/bad_scans/_delta_log",
        "local/quarantine/bad_checkins/_delta_log"
    )
    foreach ($p in $paths) {
        $out = docker exec minio mc ls $p 2>&1
        if ($LASTEXITCODE -eq 0 -and $out) {
            Write-Host "  OK: $p" -ForegroundColor Green
        } else {
            Write-Host "  EMPTY/MISSING: $p" -ForegroundColor Yellow
        }
    }
}

Test-Step "Spark cluster" {
    $j = curl.exe -s http://localhost:8082/json/ | ConvertFrom-Json
    Write-Host "  cores: used=$($j.coresused) free=$($j.coresfree)"
    $expectedApps = @("TurnstileIngestion", "CDCIngestion", "VisitorCheckinsIngestion")
    foreach ($expected in $expectedApps) {
        $match = $j.activeapps | Where-Object { $_.name -match $expected }
        if ($match) {
            Write-Host "  ACTIVE: $($match.name)" -ForegroundColor Green
        } else {
            Write-Host "  MISSING: $expected" -ForegroundColor Yellow
        }
    }
}

Test-Step "Mart freshness" {
    $query = "SELECT COUNT(*) FROM delta.core.mart_operational_pulse WHERE CAST(event_hour AS DATE) = CURRENT_DATE"
    $result = docker exec trino trino --catalog delta --schema core --execute $query --output-format CSV 2>&1
    if ($LASTEXITCODE -eq 0) {
        $count = ($result.Trim() -replace '"', '')
        Write-Host "  Today's mart rows: $count" -ForegroundColor Green
    } else {
        Write-Host "  Mart query failed - run dbt run" -ForegroundColor Yellow
        Write-Host "  $result"
    }
}

Test-Step "Trino tables" {
    $query = "SHOW TABLES FROM delta.core"
    $result = docker exec trino trino --execute $query 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host $result
    } else {
        Write-Host "  Trino CLI failed - query manually at http://localhost:8080" -ForegroundColor Yellow
    }
}

Write-Host "`n=== Summary ===" -ForegroundColor Cyan
if ($ok) {
    Write-Host "Checks passed (empty Delta paths are OK before demo data flows)." -ForegroundColor Green
} else {
    Write-Host "Some checks failed - see docs/RUNBOOK.md" -ForegroundColor Red
}

Write-Host "`ndbt (after data flows):" -ForegroundColor White
Write-Host "  cd dbt"
Write-Host "  dbt run --profiles-dir ."
Write-Host "  dbt test --profiles-dir ."
