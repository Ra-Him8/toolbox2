# PixelForge - Desktop Shortcut Creator
# Run this script after building the release executable to create a desktop shortcut

$AppName = "PixelForge"
$ExePath = "$PSScriptRoot\build\windows\x64\runner\Release\toolbox.exe"
$ShortcutPath = "$env:USERPROFILE\Desktop\$AppName.lnk"

# Check if executable exists
if (-not (Test-Path $ExePath)) {
    Write-Host "Error: Executable not found at $ExePath" -ForegroundColor Red
    Write-Host "Please build the release version first with: flutter build windows --release" -ForegroundColor Yellow
    exit 1
}

# Create WScript Shell COM object
$WshShell = New-Object -ComObject WScript.Shell

# Create shortcut
$Shortcut = $WshShell.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = $ExePath
$Shortcut.WorkingDirectory = Split-Path $ExePath
$Shortcut.Description = "PixelForge - Professional Image Processing Suite"
$Shortcut.IconLocation = "$ExePath,0"
$Shortcut.Save()

Write-Host ""
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "  PixelForge Desktop Shortcut Created!" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Shortcut location: $ShortcutPath" -ForegroundColor White
Write-Host ""
Write-Host "You can now launch PixelForge from your desktop!" -ForegroundColor Yellow
