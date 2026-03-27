param(
    [ValidateSet("run", "build-debug", "build-release", "build-aab", "help")]
    [string]$Action = "run",
    [string]$EmulatorName = "Pixel_6",
    [int]$TimeoutSeconds = 180,
    [switch]$SkipPubGet
)

$ErrorActionPreference = "Continue"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "flutter is not in PATH. Please open a terminal where Flutter is available."
}

Set-Location -LiteralPath $PSScriptRoot

function Show-Usage {
    Write-Host "Usage examples:"
    Write-Host "  .\start_app.ps1                          # run on emulator"
    Write-Host "  .\start_app.ps1 -Action run"
    Write-Host "  .\start_app.ps1 -Action build-debug"
    Write-Host "  .\start_app.ps1 -Action build-release"
    Write-Host "  .\start_app.ps1 -Action build-aab"
    Write-Host "  .\start_app.ps1 -Action build-release -SkipPubGet"
}

function Ensure-PubGet {
    if ($SkipPubGet) {
        return
    }

    Write-Host "Running flutter pub get..."
    flutter pub get
}

function Get-RunningEmulatorId {
    $output = flutter devices 2>$null
    if (-not $output) {
        return $null
    }

    $text = ($output -join "`n")
    $match = [regex]::Match($text, "emulator-\d+")
    if ($match.Success) {
        return $match.Value
    }

    return $null
}

if ($Action -eq "help") {
    Show-Usage
    exit 0
}

Ensure-PubGet

switch ($Action) {
    "build-debug" {
        Write-Host "Building debug APK..."
        flutter build apk --debug
        Write-Host "APK: build\app\outputs\flutter-apk\app-debug.apk"
        exit $LASTEXITCODE
    }
    "build-release" {
        Write-Host "Building release APK..."
        flutter build apk --release
        Write-Host "APK: build\app\outputs\flutter-apk\app-release.apk"
        exit $LASTEXITCODE
    }
    "build-aab" {
        Write-Host "Building Android App Bundle..."
        flutter build appbundle --release
        Write-Host "AAB: build\app\outputs\bundle\release\app-release.aab"
        exit $LASTEXITCODE
    }
    "run" {
        $deviceId = Get-RunningEmulatorId

        if (-not $deviceId) {
            Write-Host "Launching emulator '$EmulatorName'..."
            flutter emulators --launch $EmulatorName | Out-Host

            $watch = [System.Diagnostics.Stopwatch]::StartNew()
            while ($watch.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
                Start-Sleep -Seconds 2
                $deviceId = Get-RunningEmulatorId
                if ($deviceId) {
                    break
                }
            }
        }

        if (-not $deviceId) {
            throw "No running Android emulator found after $TimeoutSeconds seconds."
        }

        Write-Host "Using device: $deviceId"
        flutter run -d $deviceId
    }
}
