# Stop AidMate local development stack
$ErrorActionPreference = "Stop"

Write-Host "Stopping AidMate services..."
docker compose down
Write-Host "Services stopped."

