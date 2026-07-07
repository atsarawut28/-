# Setup script for Node.js and Git (Portable versions)
$ErrorActionPreference = "Stop"

# Create a .bin folder inside the workspace
$BinDir = "c:\Users\DTB04\Downloads\TT\.bin"
if (-not (Test-Path $BinDir)) {
    New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
}

$NodeZip = "$BinDir\node.zip"
$NodeExtractDir = "$BinDir\node_temp"
$NodeDestDir = "$BinDir\node"

$GitZip = "$BinDir\git.zip"
$GitDestDir = "$BinDir\git"

# Download and Extract Node.js if not already present
if (-not (Test-Path "$NodeDestDir\node.exe")) {
    Write-Host "Downloading portable Node.js v20.11.0..."
    # Using Node 20.11.0 x64 zip
    Invoke-WebRequest -Uri "https://nodejs.org/dist/v20.11.0/node-v20.11.0-win-x64.zip" -OutFile $NodeZip
    
    Write-Host "Extracting Node.js..."
    Expand-Archive -Path $NodeZip -DestinationPath $NodeExtractDir -Force
    
    # Move the extracted inner folder to final destination
    $InnerFolder = Get-ChildItem $NodeExtractDir | Select-Object -First 1
    Move-Item -Path $InnerFolder.FullName -Destination $NodeDestDir -Force
    
    # Clean up
    Remove-Item $NodeZip -Force
    Remove-Item $NodeExtractDir -Recurse -Force
    Write-Host "Node.js setup completed."
} else {
    Write-Host "Node.js already exists."
}

# Download and Extract MinGit if not already present
if (-not (Test-Path "$GitDestDir\cmd\git.exe")) {
    Write-Host "Downloading MinGit..."
    # MinGit v2.43.0 64-bit
    Invoke-WebRequest -Uri "https://github.com/git-for-windows/git/releases/download/v2.43.0.windows.1/MinGit-2.43.0-64-bit.zip" -OutFile $GitZip
    
    Write-Host "Extracting MinGit..."
    if (-not (Test-Path $GitDestDir)) {
        New-Item -ItemType Directory -Force -Path $GitDestDir | Out-Null
    }
    Expand-Archive -Path $GitZip -DestinationPath $GitDestDir -Force
    
    # Clean up
    Remove-Item $GitZip -Force
    Write-Host "MinGit setup completed."
} else {
    Write-Host "MinGit already exists."
}

# Print paths for verification
Write-Host "Node Path: $NodeDestDir\node.exe"
Write-Host "Git Path: $GitDestDir\cmd\git.exe"
