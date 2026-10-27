Write-Host "[MAYA] Ensuring build directory permissions and unlocking assets..." -ForegroundColor Cyan
attrib -r "build" *>$null
attrib -r "build\*" /s /d *>$null
if (Test-Path "build\flutter_assets") {
    Remove-Item -Recurse -Force "build\flutter_assets" -ErrorAction SilentlyContinue
}
Write-Host "[MAYA] Launching Flutter on Edge..." -ForegroundColor Green
flutter run -d edge $args
