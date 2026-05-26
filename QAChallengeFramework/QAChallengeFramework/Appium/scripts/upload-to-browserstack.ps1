Param(
    [string]$AppPath = "./QAChallengeApp.app",
    [string]$Username = $env:BROWSERSTACK_USERNAME,
    [string]$AccessKey = $env:BROWSERSTACK_ACCESS_KEY,
    [string]$OutputFile = "./.browserstack_app_id"
)

function Write-Log {
    param([string]$Message, [string]$Level = "INFO", [ConsoleColor]$Color = "White")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $Color
}

Write-Log "=== BrowserStack App Upload Script Started ===" "INFO" Cyan
Write-Log "Parameters: AppPath='$AppPath', OutputFile='$OutputFile', Username='$Username'" "INFO"

# Step 1: Validate app path
Write-Log "Step 1: Validating app path '$AppPath'..." "INFO" Yellow
if (-not (Test-Path $AppPath)) {
    Write-Log "App path '$AppPath' not found." "ERROR" Red
    exit 1
}
Write-Log "App path validated successfully." "INFO" Green

# Step 2: Validate credentials
Write-Log "Step 2: Validating BrowserStack credentials..." "INFO" Yellow
if (-not $Username -or -not $AccessKey) {
    Write-Log "BrowserStack credentials are required. Set BROWSERSTACK_USERNAME and BROWSERSTACK_ACCESS_KEY or pass them as parameters." "ERROR" Red
    exit 1
}
Write-Log "Credentials validated (username: $Username)." "INFO" Green

# Step 3: Prepare upload endpoint and auth header
Write-Log "Step 3: Preparing upload endpoint and authorization header..." "INFO" Yellow
$uri = 'https://api-cloud.browserstack.com/app-automate/upload'
$pair = "$Username:$AccessKey"
$bytes = [System.Text.Encoding]::ASCII.GetBytes($pair)
$b64 = [Convert]::ToBase64String($bytes)
$headers = @{ Authorization = "Basic $b64" }
Write-Log "Upload endpoint: $uri" "INFO"
Write-Log "Authorization header prepared." "INFO" Green

# Step 4: Zip app if it is a directory
Write-Log "Step 4: Checking if app needs to be zipped..." "INFO" Yellow
$tempZip = $null
if ((Get-Item $AppPath).PSIsContainer) {
    $zipName = [IO.Path]::GetFileNameWithoutExtension((Get-Item $AppPath).Name) + ".zip"
    $tempZip = Join-Path $env:TEMP $zipName
    Write-Log "App is a directory. Will zip to: $tempZip" "INFO"
    if (Test-Path $tempZip) {
        Write-Log "Existing zip found at '$tempZip', removing it..." "INFO"
        Remove-Item $tempZip -Force
    }
    Write-Log "Compressing '$AppPath' to '$tempZip'..." "INFO"
    Compress-Archive -Path $AppPath -DestinationPath $tempZip
    Write-Log "Compression complete." "INFO" Green
    $uploadPath = $tempZip
} else {
    Write-Log "App is a file, no zipping required." "INFO" Green
    $uploadPath = $AppPath
}

# Step 5: Upload app to BrowserStack
Write-Log "Step 5: Uploading '$uploadPath' to BrowserStack..." "INFO" Yellow
$fileSizeMB = [math]::Round((Get-Item $uploadPath).Length / 1MB, 2)
Write-Log "File size: $fileSizeMB MB" "INFO"

try {
    Write-Log "Sending POST request to BrowserStack API..." "INFO"
    $response = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers -Form @{ file = Get-Item $uploadPath }
    Write-Log "HTTP request completed successfully." "INFO" Green
} catch {
    Write-Log "Upload request failed: $_" "ERROR" Red
    if ($tempZip -and (Test-Path $tempZip)) {
        Write-Log "Cleaning up temporary zip file '$tempZip'..." "INFO"
        Remove-Item $tempZip -Force
    }
    exit 1
}

# Step 6: Parse and save the response
Write-Log "Step 6: Processing BrowserStack response..." "INFO" Yellow
if ($response -and $response.app_url) {
    $appId = $response.app_url
    Write-Log "Upload successful. App URL: $appId" "INFO" Green
    Write-Log "Saving app URL to output file '$OutputFile'..." "INFO"
    Set-Content -Path $OutputFile -Value $appId
    Write-Log "App URL saved to '$OutputFile'." "INFO" Green
    Write-Log "To use this app, set: `$env:BROWSERSTACK_APP_ID = '$appId'" "INFO" Cyan
} else {
    Write-Log "Unexpected or empty response received from BrowserStack." "WARN" Yellow
    Write-Log "Raw response:" "WARN" Yellow
    Write-Host ($response | ConvertTo-Json -Depth 5)
}

# Step 7: Cleanup
Write-Log "Step 7: Cleaning up temporary files..." "INFO" Yellow
if ($tempZip -and (Test-Path $tempZip)) {
    Remove-Item $tempZip -Force
    Write-Log "Temporary zip '$tempZip' removed." "INFO" Green
} else {
    Write-Log "No temporary files to clean up." "INFO"
}

Write-Log "=== BrowserStack App Upload Script Finished ===" "INFO" Cyan
