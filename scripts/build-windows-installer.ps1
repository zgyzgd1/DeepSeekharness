# DeepSeek Harness Windows Installer Build Script
# Creates a self-extracting ZIP package with start scripts
# No external dependencies (no Inno Setup needed)
# Usage: powershell -ExecutionPolicy Bypass -File scripts\build-windows-installer.ps1

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectRoot

$deployDir = Join-Path $projectRoot "dist\package_new"
$outputDir = Join-Path $projectRoot "dist\installer"
$installerDir = Join-Path $projectRoot "installer"

function Write-Step($msg) { Write-Host "`n=== $msg ===" -ForegroundColor Cyan }

# ── Step 0: Clean previous output ──────────────────────────────────────────
Write-Step "Cleaning previous build"
if (Test-Path $deployDir) { Remove-Item -Recurse -Force $deployDir -ErrorAction SilentlyContinue }
if (Test-Path $outputDir) { Remove-Item -Recurse -Force $outputDir -ErrorAction SilentlyContinue }
New-Item -ItemType Directory -Path $outputDir -Force | Out-Null

# ── Step 1: Build the project ──────────────────────────────────────────────
Write-Step "Building project (pnpm run build)"
pnpm run build
if ($LASTEXITCODE -ne 0) { throw "Build failed" }

# ── Step 2: Deploy with all dependencies ───────────────────────────────────
Write-Step "Deploying package (pnpm deploy --legacy)"
pnpm --filter "@deepseek-ai/dsh" deploy --legacy $deployDir
if ($LASTEXITCODE -ne 0) { throw "Deploy failed" }

# ── Step 3: Copy web-frontend dist (not included by pnpm deploy) ───────────
Write-Step "Copying web-frontend dist"
$wfPath = Join-Path $deployDir "node_modules\@deepseek-ai\dsh-web-frontend"
$webDistSource = Join-Path $projectRoot "apps\web\dist"
if (-not (Test-Path $webDistSource)) { throw "apps/web/dist not found - run build first" }
New-Item -ItemType Directory -Path (Join-Path $wfPath "dist") -Force | Out-Null
Copy-Item -Path "$webDistSource\*" -Destination (Join-Path $wfPath "dist") -Recurse -Force
Copy-Item -Path (Join-Path $projectRoot "apps\web\package.json") -Destination $wfPath -Force

# ── Step 4: Download portable Node.js ──────────────────────────────────────
Write-Step "Downloading portable Node.js"
$nodeVersion = "v24.19.0"
$nodeUrl = "https://nodejs.org/dist/$nodeVersion/node-$nodeVersion-win-x64.zip"
$nodeZip = Join-Path $env:TEMP "node-$nodeVersion-win-x64.zip"
$nodeDir = Join-Path $deployDir "node"
New-Item -ItemType Directory -Path $nodeDir -Force | Out-Null

if (-not (Test-Path $nodeZip)) {
    Write-Host "  Downloading from $nodeUrl ..."
    Invoke-WebRequest -Uri $nodeUrl -OutFile $nodeZip -UseBasicParsing
}

Write-Host "  Extracting Node.js..."
$nodeExtractDir = Join-Path $env:TEMP "node-$nodeVersion-win-x64"
if (Test-Path $nodeExtractDir) { Remove-Item -Recurse -Force $nodeExtractDir }
Expand-Archive -Path $nodeZip -DestinationPath $env:TEMP -Force
Copy-Item -Path (Join-Path $nodeExtractDir "node.exe") -Destination $nodeDir -Force
Write-Host "  Node.js $nodeVersion installed at $nodeDir"

# ── Step 5: Copy launcher scripts ──────────────────────────────────────────
Write-Step "Copying launcher scripts"
Copy-Item -Path (Join-Path $installerDir "start-web.bat") -Destination $deployDir -Force
Copy-Item -Path (Join-Path $installerDir "stop-web.bat") -Destination $deployDir -Force

# ── Step 6: Check size ─────────────────────────────────────────────────────
$totalSize = (Get-ChildItem $deployDir -Recurse -ErrorAction SilentlyContinue |
    Measure-Object -Property Length -Sum).Sum
Write-Host "  Package size: $([math]::Round($totalSize / 1MB, 1)) MB" -ForegroundColor Yellow

# ── Step 7: Create installer (self-extracting batch + ZIP) ─────────────────
Write-Step "Creating installer package"

# 7a: Create the ZIP package
$zipPath = Join-Path $outputDir "dsh-web-portable-0.1.0-rc.5.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path "$deployDir\*" -DestinationPath $zipPath -CompressionLevel Optimal
$zipSize = (Get-Item $zipPath).Length / 1MB
Write-Host "  ZIP: $zipPath ($([math]::Round($zipSize, 1)) MB)" -ForegroundColor Green

# 7b: Create a self-extracting installer batch script
$installerBat = Join-Path $outputDir "dsh-web-setup-0.1.0-rc.5.bat"
$batContent = @"
@echo off
title DeepSeek Harness Web Installer
setlocal enabledelayedexpansion

echo ============================================
echo   DeepSeek Harness Web Installer v0.1.0-rc.5
echo ============================================
echo.

REM Detect the directory containing this script
set "SCRIPT_DIR=%~dp0"
set "ZIP_FILE=%SCRIPT_DIR%dsh-web-portable-0.1.0-rc.5.zip"

REM Default install location
set "INSTALL_DIR=%LOCALAPPDATA%\Programs\DeepSeek Harness"

REM Parse command line args
:parse
if "%~1"=="" goto install
if /i "%~1"=="/S" set "INSTALL_DIR=%~2" & shift & shift & goto parse
if /i "%~1"=="/silent" set "SILENT=1" & shift & goto parse
shift
goto parse

:install
if not exist "%ZIP_FILE%" (
    echo Error: dsh-web-portable-0.1.0-rc.5.zip not found!
    echo Please ensure both files are in the same directory.
    pause
    exit /b 1
)

if not defined SILENT (
    set /p "INSTALL_DIR=Install to [%INSTALL_DIR%]: "
)

echo.
echo Installing to: %INSTALL_DIR%
echo.

REM Create install directory
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

REM Extract using PowerShell
echo Extracting files...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Expand-Archive -Path '%ZIP_FILE%' -DestinationPath '%INSTALL_DIR%' -Force"

if %ERRORLEVEL% neq 0 (
    echo Extraction failed!
    pause
    exit /b 1
)

echo.
echo Installation complete!
echo.

REM Create desktop shortcut
set "DESKTOP=%USERPROFILE%\Desktop"
set "LNK=%DESKTOP%\DeepSeek Harness Web.lnk"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ws = New-Object -ComObject WScript.Shell; $lnk = $ws.CreateShortcut('%LNK%'); $lnk.TargetPath = '%INSTALL_DIR%\start-web.bat'; $lnk.WorkingDirectory = '%INSTALL_DIR%'; $lnk.WindowStyle = 1; $lnk.Description = 'Launch DeepSeek Harness web server'; $lnk.IconLocation = 'C:\Windows\System32\shell32.dll,13'; $lnk.Save()"

echo Desktop shortcut created: %LNK%

REM Create start menu shortcut
set "STARTMENU=%APPDATA%\Microsoft\Windows\Start Menu\Programs\DeepSeek Harness"
if not exist "%STARTMENU%" mkdir "%STARTMENU%"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ws = New-Object -ComObject WScript.Shell; $lnk = $ws.CreateShortcut('%STARTMENU%\DeepSeek Harness Web.lnk'); $lnk.TargetPath = '%INSTALL_DIR%\start-web.bat'; $lnk.WorkingDirectory = '%INSTALL_DIR%'; $lnk.WindowStyle = 1; $lnk.Description = 'Launch DeepSeek Harness web server'; $lnk.IconLocation = 'C:\Windows\System32\shell32.dll,13'; $lnk.Save()"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ws = New-Object -ComObject WScript.Shell; $lnk = $ws.CreateShortcut('%STARTMENU%\Stop DeepSeek Harness Web.lnk'); $lnk.TargetPath = '%INSTALL_DIR%\stop-web.bat'; $lnk.WorkingDirectory = '%INSTALL_DIR%'; $lnk.WindowStyle = 1; $lnk.Description = 'Stop DeepSeek Harness web server'; $lnk.Save()"

echo Start Menu shortcuts created.
echo.
echo ============================================
echo  Installation Complete!
echo ============================================
echo.
echo  Install location: %INSTALL_DIR%
echo  Web URL:          http://127.0.0.1:3080
echo.
echo  To start: Double-click "DeepSeek Harness Web" on your Desktop
echo  To stop:  Close the command window or use Stop shortcut
echo.

if not defined SILENT (
    set /p "LAUNCH=Launch DeepSeek Harness Web now? (Y/N): "
    if /i "!LAUNCH!"=="Y" start "" "%INSTALL_DIR%\start-web.bat"
)

pause
"@

Set-Content -Path $installerBat -Value $batContent -Encoding ASCII

Write-Host "`n=== BUILD COMPLETE ===" -ForegroundColor Green
Write-Host "Installer: $installerBat" -ForegroundColor Green
Write-Host "Package:   $zipPath" -ForegroundColor Green
Write-Host "ZIP size:  $([math]::Round($zipSize, 1)) MB" -ForegroundColor Green
Write-Host ""
Write-Host "To install: Run dsh-web-setup-0.1.0-rc.5.bat on target machine"
Write-Host "Both files (bat + zip) must be in the same directory."
