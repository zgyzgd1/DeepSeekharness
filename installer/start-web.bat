@echo off
title DeepSeek Harness Web
cd /d "%~dp0"

REM 清理 3080 端口
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3080 " ^| findstr "LISTENING"') do (
    echo Stopping process on port 3080: %%a
    taskkill /PID %%a /F >nul 2>&1
)

REM 使用内嵌的 Node.js
set "PATH=%~dp0node;%PATH%"

echo Starting DeepSeek Harness Web...
echo URL: http://127.0.0.1:3080
echo Press Ctrl+C to stop.
echo.

node lib\bin.js web
pause
