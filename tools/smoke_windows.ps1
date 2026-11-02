param([string]$GodotExe = 'godot')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Write-Host "Project: $root"
Write-Host "Godot: $GodotExe"

& $GodotExe --headless --path $root --import
if ($LASTEXITCODE -ne 0) { throw "Godot import failed with exit code $LASTEXITCODE" }

& $GodotExe --headless --path $root --quit-after 3
if ($LASTEXITCODE -ne 0) { throw "Godot startup smoke test failed with exit code $LASTEXITCODE" }

Write-Host "Headless checks passed. This does NOT verify graphics, MediaPipe, controller or haptics." -ForegroundColor Green
