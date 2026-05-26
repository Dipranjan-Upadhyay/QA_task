Param(
    [switch]$StartAppium,
    [string]$DeviceName = "iPhone 15",
    [string]$PlatformVersion = "17.0",
    [string]$AppPath = "./QAChallengeApp.app"
)

function Write-Log {
    param([string]$Message, [string]$Level = "INFO", [ConsoleColor]$Color = "White")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $Color
}

Write-Log "=== iOS Test Runner Started ===" "INFO" Cyan
Write-Log "Parameters: DeviceName='$DeviceName', PlatformVersion='$PlatformVersion', AppPath='$AppPath', StartAppium=$StartAppium" "INFO"

# Step 1: Resolve working directory
Write-Log "Step 1: Resolving script root directory..." "INFO" Yellow
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root
Write-Log "Working directory set to: $root" "INFO" Green

# Step 2: Validate app path and set environment variables
Write-Log "Step 2: Validating app path and setting environment variables..." "INFO" Yellow
if (Test-Path $AppPath) {
    $env:APP_PATH = (Resolve-Path $AppPath).ProviderPath
    Write-Log "App path resolved: $env:APP_PATH" "INFO" Green
} else {
    Write-Log "App path '$AppPath' not found. Provide a valid -AppPath (e.g. -AppPath './build/QAChallengeApp.app')." "ERROR" Red
    exit 1
}

$env:DEVICE_NAME = $DeviceName
$env:PLATFORM_VERSION = $PlatformVersion
Write-Log "Environment variables set:" "INFO"
Write-Log "  DEVICE_NAME     = $env:DEVICE_NAME" "INFO"
Write-Log "  PLATFORM_VERSION = $env:PLATFORM_VERSION" "INFO"
Write-Log "  APP_PATH        = $env:APP_PATH" "INFO"

# Step 3: Start Appium server (optional)
if ($StartAppium) {
    Write-Log "Step 3: Starting Appium server in the background..." "INFO" Yellow
    Start-Process -FilePath "npx" -ArgumentList "appium" -WindowStyle Hidden -PassThru | Out-Null
    Write-Log "Appium process launched. Waiting 2 seconds for server to initialize..." "INFO"
    Start-Sleep -Seconds 2
    Write-Log "Appium server should be ready." "INFO" Green
} else {
    Write-Log "Step 3: Skipping Appium server start (-StartAppium not specified)." "INFO" Yellow
}

# Step 4: Run WebdriverIO tests
Write-Log "Step 4: Launching tests via WebdriverIO (wdio.conf.js)..." "INFO" Yellow
$npxCmd = "npx wdio run config/wdio.conf.js"
Write-Log "Executing: $npxCmd" "INFO"
Invoke-Expression $npxCmd
$exitCode = $LASTEXITCODE
Write-Log "WebdriverIO process exited with code: $exitCode" "INFO"

# Step 5: Report result
Write-Log "Step 5: Test run complete." "INFO" Yellow
if ($exitCode -eq 0) {
    Write-Log "All tests passed successfully." "INFO" Green
} else {
    Write-Log "Tests finished with exit code $exitCode. Check output above for failures." "WARN" Yellow
}

Write-Log "=== iOS Test Runner Finished ===" "INFO" Cyan
