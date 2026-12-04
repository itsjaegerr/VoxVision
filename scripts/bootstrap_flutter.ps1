$ErrorActionPreference = "Stop"

$appDirectory = Join-Path $PSScriptRoot "..\app"
Push-Location $appDirectory
try {
    $needsPlatformScaffold = -not (Test-Path ".\android") -or -not (Test-Path ".\windows")
    if ($needsPlatformScaffold) {
        flutter create --platforms=android,windows --project-name voxvision_ai .
        if ($LASTEXITCODE -ne 0) {
            throw "Flutter platform scaffolding failed. Enable Windows Developer Mode to allow plugin symlinks, then retry."
        }
    }
    flutter pub get
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter dependency resolution failed."
    }
}
finally {
    Pop-Location
}
