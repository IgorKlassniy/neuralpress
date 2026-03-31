$ErrorActionPreference = "Stop"

Write-Host "Setting up FFmpeg for media_optimizer..."

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$ffmpegRoot = Join-Path $projectRoot "ffmpeg"
$ffmpegBinDir = Join-Path $ffmpegRoot "bin"
$tempDir = Join-Path $projectRoot ".tmp_ffmpeg_setup"
$archivePath = Join-Path $tempDir "ffmpeg.zip"

# FFmpeg Windows build (essentials).
$downloadUrl = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"

if (Test-Path $ffmpegBinDir) {
    Write-Host "FFmpeg already exists at: $ffmpegBinDir"
    Write-Host "Nothing to do."
    exit 0
}

New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
New-Item -ItemType Directory -Path $ffmpegRoot -Force | Out-Null

Write-Host "Downloading FFmpeg..."
Invoke-WebRequest -Uri $downloadUrl -OutFile $archivePath

Write-Host "Extracting archive..."
Expand-Archive -Path $archivePath -DestinationPath $tempDir -Force

# Find extracted folder that contains ffmpeg.exe inside /bin.
$ffmpegExe = Get-ChildItem -Path $tempDir -Recurse -Filter "ffmpeg.exe" |
    Where-Object { $_.DirectoryName -match "\\bin$" } |
    Select-Object -First 1

if (-not $ffmpegExe) {
    throw "Could not locate ffmpeg.exe in downloaded archive."
}

$sourceBinDir = Split-Path -Parent $ffmpegExe.FullName

Write-Host "Copying binaries to project ffmpeg/bin..."
New-Item -ItemType Directory -Path $ffmpegBinDir -Force | Out-Null
Copy-Item -Path (Join-Path $sourceBinDir "*") -Destination $ffmpegBinDir -Recurse -Force

Write-Host "Cleaning up temporary files..."
if (Test-Path $tempDir) {
    Remove-Item -Path $tempDir -Recurse -Force
}

Write-Host "Done. FFmpeg binaries installed at: $ffmpegBinDir"
