param(
    [string]$EmulatorName = "Pixel_6",
    [int]$TimeoutSeconds = 180
)

$ErrorActionPreference = "Continue"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "flutter is not in PATH. Please open a terminal where Flutter is available."
}

Set-Location -LiteralPath $PSScriptRoot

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
