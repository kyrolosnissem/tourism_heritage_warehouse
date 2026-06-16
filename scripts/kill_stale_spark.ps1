# Kill stale Spark applications via Master REST API (port 8082)
param(
    [switch]$NonInteractive
)

$ErrorActionPreference = "Continue"

Write-Host "=== Spark App Cleanup ===" -ForegroundColor Cyan

try {
    $json = curl.exe -s http://localhost:8082/json/ | ConvertFrom-Json
} catch {
    Write-Error "Cannot reach Spark Master at http://localhost:8082 - is spark container running?"
    exit 1
}

Write-Host "Worker cores: used=$($json.coresused) free=$($json.coresfree)" -ForegroundColor White

$toKill = @()
foreach ($app in $json.activeapps) {
    $name = $app.name
    $id = $app.id
    $cores = $app.cores
    Write-Host "ACTIVE: $id | $name | cores=$cores"
    if ($NonInteractive) {
        $toKill += $id
    } elseif ($name -match "TurnstileIngestion" -and $cores -ge 2) {
        $toKill += $id
    }
}

if (-not $NonInteractive -and $json.coresfree -eq 0 -and $json.activeapps.Count -gt 0) {
    Write-Host "`nNo free cores. Active app IDs:" -ForegroundColor Yellow
    foreach ($app in $json.activeapps) {
        Write-Host "  $($app.id) - $($app.name)"
        $toKill += $app.id
    }
}

$toKill = $toKill | Select-Object -Unique

if ($toKill.Count -eq 0) {
    Write-Host "`nNo apps to kill." -ForegroundColor Green
    exit 0
}

if (-not $NonInteractive) {
    $confirm = Read-Host "Kill $($toKill.Count) app(s)? (y/N)"
    if ($confirm -ne "y" -and $confirm -ne "Y") {
        Write-Host "Cancelled."
        exit 0
    }
}

foreach ($id in $toKill) {
    Write-Host "Killing $id ..." -ForegroundColor Yellow
    curl.exe -s -X POST "http://localhost:8082/app/kill/" -d "id=$id&terminate=true" | Out-Null
}

Start-Sleep -Seconds 3
$json2 = curl.exe -s http://localhost:8082/json/ | ConvertFrom-Json
Write-Host "`nAfter cleanup: coresused=$($json2.coresused) coresfree=$($json2.coresfree)" -ForegroundColor Green
