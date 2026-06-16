python "$PSScriptRoot\register_trino_tables.py"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "All Trino tables registered successfully." -ForegroundColor Green
