# run_logic_tests.ps1
# Automates execution of pure business logic/unit tests without building UI assets.

$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -Path "$ProjectDir/app"

Write-Host "Starting business logic validation suite..." -ForegroundColor Cyan
flutter test --no-test-assets --tags logic

if ($LASTEXITCODE -eq 0) {
    Write-Host "Success: All logic tests passed!" -ForegroundColor Green
} else {
    Write-Host "Error: Test suite encountered failures." -ForegroundColor Red
}
