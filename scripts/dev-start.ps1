# Start AidMate local development stack
$ErrorActionPreference = "Stop"

Write-Host "Starting AidMate services with Docker Compose..."
docker compose up -d
Write-Host "Services started. Backend API: http://localhost:8080"

