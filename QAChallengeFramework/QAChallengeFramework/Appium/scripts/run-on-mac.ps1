Param(
    [Parameter(Mandatory=$true)][string]$MacHost,
    [Parameter(Mandatory=$true)][string]$MacUser,
    [Parameter(Mandatory=$true)][string]$MacKeyPath,
    [string]$AppPath = "./QAChallengeApp.app",
    [string]$RemoteDir = "/tmp/qa_challenge_app",
    [string]$RemoteScript = "/tmp/qa_challenge_app/run-remote-tests.sh"
)

function Write-Log {
    param([string]$Message, [string]$Level = "INFO", [ConsoleColor]$Color = "White")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $Color
}

Write-Log "=== Run-On-Mac Script Started ===" "INFO" Cyan
Write-Log "Parameters: MacHost='$MacHost', MacUser='$MacUser', MacKeyPath='$MacKeyPath'" "INFO"
Write-Log "            AppPath='$AppPath', RemoteDir='$RemoteDir', RemoteScript='$RemoteScript'" "INFO"

# Step 1: Validate local app path
Write-Log "Step 1: Validating local app path '$AppPath'..." "INFO" Yellow
if (-not (Test-Path $AppPath)) {
    Write-Log "App path '$AppPath' not found locally." "ERROR" Red
    exit 1
}
Write-Log "App path validated successfully." "INFO" Green

# Step 2: Create remote directory via SSH
Write-Log "Step 2: Creating remote directory '$RemoteDir' on '$MacHost'..." "INFO" Yellow
Write-Log "Running: ssh -i $MacKeyPath $MacUser@$MacHost 'mkdir -p $RemoteDir'" "INFO"
ssh -i $MacKeyPath $MacUser@$MacHost "mkdir -p $RemoteDir"
Write-Log "Remote directory created (or already exists)." "INFO" Green

# Step 3: Zip app if it is a directory
Write-Log "Step 3: Checking if app needs to be zipped for transfer..." "INFO" Yellow
$tempZip = $null
if ((Get-Item $AppPath).PSIsContainer) {
    $zipName = [IO.Path]::GetFileNameWithoutExtension((Get-Item $AppPath).Name) + ".zip"
    $tempZip = Join-Path $env:TEMP $zipName
    Write-Log "App is a directory. Will zip to: $tempZip" "INFO"
    if (Test-Path $tempZip) {
        Write-Log "Existing zip found, removing: $tempZip" "INFO"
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

# Step 4: Copy app to Mac via SCP
Write-Log "Step 4: Copying '$uploadPath' to '${MacHost}:$RemoteDir'..." "INFO" Yellow
$fileSizeMB = [math]::Round((Get-Item $uploadPath).Length / 1MB, 2)
Write-Log "File size: $fileSizeMB MB" "INFO"
Write-Log "Running: scp -i $MacKeyPath $uploadPath $MacUser@${MacHost}:$RemoteDir/" "INFO"
scp -i $MacKeyPath $uploadPath "${MacUser}@${MacHost}:$RemoteDir/"
Write-Log "File transfer complete." "INFO" Green

# Step 5: Create remote runner script
Write-Log "Step 5: Generating remote runner script content..." "INFO" Yellow
$uploadFileName = (Get-Item $uploadPath).Name
$remoteScriptContent = @"
#!/usr/bin/env bash
set -e
cd $RemoteDir
if [ -f "$uploadFileName" ] && [[ "$uploadFileName" == *.zip ]]; then
  unzip -o "$uploadFileName"
fi
# Assume repository with tests exists on remote; this script should be adapted to your Mac setup
# Example commands (assumes node, npm, appium, Xcode available):
# cd /path/to/project/Appium
# npm install
# npm run run:ios:appium

echo "Remote: Uploaded app and prepared environment. Please run tests on the Mac or adapt this script to your environment."
"@
Write-Log "Remote runner script content prepared." "INFO" Green

# Step 6: Upload remote runner script
Write-Log "Step 6: Uploading remote runner script to '${MacHost}:$RemoteScript'..." "INFO" Yellow
$remoteTmp = [System.IO.Path]::GetTempFileName()
Set-Content -Path $remoteTmp -Value $remoteScriptContent -NoNewline
Write-Log "Temporary local script written to: $remoteTmp" "INFO"
Write-Log "Running: scp -i $MacKeyPath $remoteTmp $MacUser@${MacHost}:$RemoteScript" "INFO"
scp -i $MacKeyPath $remoteTmp "${MacUser}@${MacHost}:$RemoteScript"
Write-Log "Setting execute permission on remote script..." "INFO"
ssh -i $MacKeyPath $MacUser@$MacHost "chmod +x $RemoteScript"
Write-Log "Remote runner script uploaded and made executable." "INFO" Green

# Step 7: Cleanup temporary files
Write-Log "Step 7: Cleaning up temporary local files..." "INFO" Yellow
if ($tempZip -and (Test-Path $tempZip)) {
    Remove-Item $tempZip -Force
    Write-Log "Temporary zip '$tempZip' removed." "INFO" Green
}
Remove-Item $remoteTmp -Force
Write-Log "Temporary script file '$remoteTmp' removed." "INFO" Green

Write-Log "App and remote helper script successfully uploaded to '${MacHost}:$RemoteDir'." "INFO" Green
Write-Log "Next step: SSH into the Mac and run: $RemoteScript" "INFO" Cyan
Write-Log "=== Run-On-Mac Script Finished ===" "INFO" Cyan
