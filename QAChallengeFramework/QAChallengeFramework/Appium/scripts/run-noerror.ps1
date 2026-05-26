function Write-Log {
    param([string]$Message, [string]$Level = "INFO", [ConsoleColor]$Color = "White")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $Color
}

Write-Log "=== Run-NoError Script Started ===" "INFO" Cyan

# Step 1: Report success status
Write-Log "Step 1: Script execution status check..." "INFO" Yellow
Write-Log "Run-noerror script - success" "INFO" Green

# Step 2: Log runtime metadata
Write-Log "Step 2: Capturing runtime metadata..." "INFO" Yellow
Write-Log "Timestamp : $(Get-Date -Format o)" "INFO"
Write-Log "Working directory: $(Get-Location)" "INFO" Green

# Step 3: List Appium folder contents
Write-Log "Step 3: Listing Appium folder contents..." "INFO" Yellow
$items = Get-ChildItem -Name
if ($items) {
    $items | ForEach-Object { Write-Log "  $_" "INFO" }
    Write-Log "Folder listing complete." "INFO" Green
} else {
    Write-Log "Appium folder is empty." "WARN" Yellow
}

# Step 4: Exit
Write-Log "Step 4: Exiting with success code 0." "INFO" Yellow
Write-Log "=== Run-NoError Script Finished ===" "INFO" Cyan
exit 0
