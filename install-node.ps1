# Set variables
$nodeVersion = "20.11.1"  # Change to desired version
$installDir = "$env:USERPROFILE\nodejs"

# Create install directory if it doesn't exist
if (-Not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir | Out-Null
}

# Download Node.js ZIP (Windows x64)
$zipUrl = "https://nodejs.org/dist/v$nodeVersion/node-v$nodeVersion-win-x64.zip"
$zipPath = "$env:TEMP\nodejs.zip"

Write-Host "Downloading Node.js v$nodeVersion..."
Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath

# Extract ZIP to install directory
Write-Host "Extracting Node.js..."
Expand-Archive -Path $zipPath -DestinationPath $installDir -Force

# Node.js folder inside ZIP has version in name, move contents up
$extractedFolder = Join-Path $installDir "node-v$nodeVersion-win-x64"
if (Test-Path $extractedFolder) {
    Move-Item -Path (Join-Path $extractedFolder "*") -Destination $installDir -Force
    Remove-Item $extractedFolder -Recurse -Force
}

# Add to user PATH if not already present
$userPath = [Environment]::GetEnvironmentVariable("PATH", "User")
if ($userPath -notlike "*$installDir*") {
    [Environment]::SetEnvironmentVariable("PATH", "$installDir;$userPath", "User")
    Write-Host "Node.js path added to your user PATH. Restart your terminal to use it."
}

# Clean up
Remove-Item $zipPath -Force

# Verify installation
Write-Host "Verifying installation..."
& "$installDir\node.exe" -v
& "$installDir\npm.cmd" -v

Write-Host "✅ Node.js installed successfully without admin rights!"
