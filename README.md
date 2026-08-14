# DeepSeek Harness Web - Windows Quick Launcher

Windows 快速启动工具包，基于 [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) 项目封装。

## 下载安装

### 方式一：安装包（推荐）

1. 前往 [Releases](https://github.com/zgyzgd1/DeepSeekharness/releases) 页面
2. 下载 `dsh-web-setup-0.1.0-rc.5.exe`
3. 双击运行，按向导完成安装
4. 安装完成后双击桌面 **DeepSeek Harness Web** 快捷方式启动
5. 浏览器访问 http://127.0.0.1:3080

### 方式二：便携版

1. 下载 `dsh-web-portable-0.1.0-rc.5.zip`
2. 解压到任意目录
3. 双击 `start-web.bat` 启动
4. 浏览器访问 http://127.0.0.1:3080

## 功能

- 内嵌 Node.js v24.19.0 运行时，无需预装 Node
- 自动清理端口占用（3080）
- 桌面快捷方式一键启动
- 可选开机自启
- 支持从控制面板卸载（安装包方式）

## 使用

| 操作 | 方法 |
|------|------|
| 启动 | 双击桌面 "DeepSeek Harness Web" |
| 停止 | 关闭命令窗口，或运行 "Stop DeepSeek Harness Web" |
| 访问 | http://127.0.0.1:3080 |

## 文件说明

| 文件 | 说明 |
|------|------|
| `installer/start-web.bat` | 启动脚本（内嵌 Node，自动清理端口） |
| `installer/stop-web.bat` | 停止脚本 |
| `installer/dsh.iss` | Inno Setup 安装包配置 |
| `scripts/build-windows-installer.ps1` | 一键打包脚本 |
| `start-web.ps1` | PowerShell 启动脚本（源码目录用） |

## 从源码构建安装包

### 前置条件

- [Node.js](https://nodejs.org/) >= 24.0.0
- [pnpm](https://pnpm.io/) >= 11.0.0
- [Inno Setup 6](https://jrsoftware.org/isinfo.php)（可选，用于生成 .exe 安装包）

### 步骤

```bash
# 克隆源码
git clone https://github.com/deepseek-ai/deepseek-harness.git
cd deepseek-harness

# 安装依赖并构建
pnpm install
pnpm run build

# 打包（自动 deploy + 下载 Node + 生成 ZIP）
powershell -ExecutionPolicy Bypass -File scripts/build-windows-installer.ps1

# 如需生成 .exe 安装包，安装 Inno Setup 后：
ISCC.exe installer/dsh.iss
```

## 技术细节

- 使用 `pnpm deploy --legacy` 提取生产依赖
- 内嵌便携版 Node.js v24.19.0（win-x64）
- 前端 dist 单独拷贝（pnpm deploy 不包含 workspace 构建产物）
- Inno Setup 安装包内嵌 ZIP，安装时通过 PowerShell 解压（避免长路径问题）

## License

MIT
