# DeepSeek Harness Web 启动脚本
# 使用系统 Node.js (v24.19.0) 启动

$ErrorActionPreference = "Stop"

# 系统 Node 路径
$nodePath = "C:\Program Files\nodejs"
$env:PATH = "$nodePath;$env:PATH"

# 项目目录
$projectDir = "D:\harness\deepseek-harness"
Set-Location $projectDir

# 检查 Node 版本
$nodeVersion = node -v
Write-Host "Node.js: $nodeVersion" -ForegroundColor Cyan

# 清理 3080 端口
$portConn = Get-NetTCPConnection -LocalPort 3080 -ErrorAction SilentlyContinue
if ($portConn) {
    $portConn | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object {
        $proc = Get-Process -Id $_ -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "正在停止占用 3080 端口的进程: $($_) ($($proc.ProcessName))" -ForegroundColor Yellow
            Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue
        }
    }
    Start-Sleep -Seconds 1
}

Write-Host "正在启动 DeepSeek Harness Web 服务..." -ForegroundColor Green
Write-Host "访问地址: http://127.0.0.1:3080" -ForegroundColor Green
Write-Host "按 Ctrl+C 停止服务" -ForegroundColor DarkGray
Write-Host ""

pnpm dsh web
