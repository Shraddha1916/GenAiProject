# PrivateGPT Interactive PowerShell Launcher
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "                PrivateGPT - Web AI Assistant" -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $PSScriptRoot

$pythonExe = if (Test-Path ".\.venv\Scripts\python.exe") { ".\.venv\Scripts\python.exe" } else { "python" }

Write-Host "Select Mode to Run:" -ForegroundColor Green
Write-Host " [1] Mock Mode   (Instant local demo, no API keys needed)" -ForegroundColor White
Write-Host " [2] OpenAI Mode (Requires OPENAI_API_KEY in .env or environment)" -ForegroundColor White
Write-Host " [3] Ollama Mode (Local offline model via Ollama: localhost:11434)" -ForegroundColor White
Write-Host ""
$choice = Read-Host "Enter your choice [1/2/3] (Default: 1)"

switch ($choice) {
    "2" {
        $env:PGPT_PROFILES = "openai"
        Write-Host "Running in OpenAI Mode..." -ForegroundColor Yellow
    }
    "3" {
        $env:PGPT_PROFILES = "ollama"
        Write-Host "Running in Ollama Local Mode..." -ForegroundColor Yellow
    }
    Default {
        $env:PGPT_PROFILES = "mock"
        Write-Host "Running in Mock Demo Mode..." -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "Opening Web UI at: http://localhost:8080/ui/" -ForegroundColor Cyan
Write-Host "API Documentation: http://localhost:8080/docs" -ForegroundColor Cyan
Write-Host ""

# Open browser asynchronously in background
Start-Job -ScriptBlock {
    Start-Sleep -Seconds 3
    Start-Process "http://localhost:8080/ui/"
} | Out-Null

# Start server
& $pythonExe -m private_gpt serve
