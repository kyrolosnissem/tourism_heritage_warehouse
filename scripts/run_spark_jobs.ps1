# Submit all three Spark streaming jobs with core limits (run in separate windows if preferred)
$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $PSScriptRoot

$packages = "org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4"
$master = "spark://spark:7077"
$base = "docker exec spark /opt/spark/bin/spark-submit --master $master --packages $packages"

Write-Host "=== Heritage Spark Jobs ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "WARNING: Kill stale apps first -> .\scripts\kill_stale_spark.ps1" -ForegroundColor Yellow
Write-Host "Worker has 4 cores. Budget: Turnstile=1, CDC=2, Visitor=1" -ForegroundColor Yellow
Write-Host ""
Write-Host "Each job blocks its terminal. Open 3 PowerShell windows and run ONE command per window." -ForegroundColor White
Write-Host ""

$jobs = @(
    @{
        Name = "Turnstile (gate-scans)"
        Cores = 1
        Script = "live_turnstile_ingestion.py"
    },
    @{
        Name = "CDC (heritage.public.*)"
        Cores = 2
        Script = "cdc_ingestion.py"
    },
    @{
        Name = "Visitor checkins"
        Cores = 1
        Script = "visitor_checkins_ingestion.py"
    }
)

$i = 1
foreach ($job in $jobs) {
    Write-Host "--- Window $i : $($job.Name) ---" -ForegroundColor Green
    Write-Host "$base --total-executor-cores $($job.Cores) /opt/spark-apps/$($job.Script)"
    Write-Host ""
    $i++
}

$runAll = Read-Host "Start all 3 in background inside Docker? (y/N)"
if ($runAll -eq "y" -or $runAll -eq "Y") {
    foreach ($job in $jobs) {
        Write-Host "Starting $($job.Name)..." -ForegroundColor Yellow
        docker exec -d spark /bin/bash -c "/opt/spark/bin/spark-submit --master $master --total-executor-cores $($job.Cores) --packages $packages /opt/spark-apps/$($job.Script) >> /tmp/spark-$($job.Script).log 2>&1"
    }
    Write-Host "Jobs started detached. Logs: docker exec spark tail -f /tmp/spark-<script>.log" -ForegroundColor Green
} else {
    Write-Host "Copy the commands above into three terminals." -ForegroundColor Cyan
}
