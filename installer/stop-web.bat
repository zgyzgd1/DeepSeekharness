@echo off
REM 停止 DeepSeek Harness Web 服务
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3080 " ^| findstr "LISTENING"') do (
    echo Stopping process on port 3080: %%a
    taskkill /PID %%a /F >nul 2>&1
)
echo DeepSeek Harness Web stopped.
timeout /t 2 >nul
