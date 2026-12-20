# Build Flutter Android release APK
$ErrorActionPreference = "Stop"

Push-Location "apps/mobile"
try {
    flutter pub get
    flutter build apk --release
    Write-Host "APK built at apps/mobile/build/app/outputs/flutter-apk/app-release.apk"
}
finally {
    Pop-Location
}

