# Agent Installer

One-click installer for **Claude Code** + **Hermes Agent** on Windows. No command line needed.

[中文文档](#中文说明)

## What It Does

Double-click the installer, and it will:

1. **Detect** your system — Node.js, Python, Git, npm
2. **Install** what's missing — silently, from China-friendly mirrors
3. **Configure** npm (Taobao) and pip (Tsinghua) mirror sources
4. **Install** Claude Code and Hermes Agent
5. **Write config** — API key, model, provider — all in one step

## Screenshots

```
┌──────────────────────────────────────────────┐
│  🤖 Agent Installer Wizard                   │
│                                              │
│  Step 1: Environment Check (auto)            │
│  Step 2: Model Configuration                 │
│  Step 3: Installation (progress + log)       │
│  Step 4: Done                                │
└──────────────────────────────────────────────┘
```

## Quick Start

### Option 1: Run the script directly

```powershell
# Right-click install-agent.ps1 → Run with PowerShell
# Or in PowerShell:
Set-ExecutionPolicy Bypass -Scope Process
.\install-agent.ps1
```

### Option 2: Build a standalone .exe

```powershell
.\build-exe.ps1
# Then double-click "AgentInstaller.exe"
```

## Configuration

| Option | What to Fill |
|--------|-------------|
| **Native Claude API** | Anthropic official API key |
| **Custom OpenAI-compatible API** | Base URL + API key + model name |
| **Skip** | Leave blank, configure manually later |

## Mirror Sources

All downloads go through China-friendly mirrors with **automatic failover** — if one mirror is down, it switches to the next.

| Component | Mirror |
|-----------|--------|
| Node.js | npmmirror.com (Taobao) |
| npm packages | registry.npmmirror.com |
| Python | Huawei Cloud |
| pip packages | Tsinghua TUNA |
| Git | gh-proxy.com → npmmirror.com |

## System Requirements

- Windows 11 (also works on Windows 10)
- Administrator privileges (for silent installs)
- Internet connection

## Build from Source

To compile the script into a standalone `.exe` using PS2EXE:

```powershell
# Install PS2EXE if you don't have it
Install-Module -Name ps2exe -Scope CurrentUser -Force

# Build
.\build-exe.ps1
```

## Project Structure

```
agent-installer-oss/
├── install-agent.ps1    # Main installer (PowerShell + WPF GUI)
├── build-exe.ps1        # Build script (compile to exe via PS2EXE)
├── LICENSE              # MIT License
└── README.md            # This file
```

## License

[MIT](LICENSE)

---

## 中文说明

一键安装 Claude Code + Hermes Agent，适合非程序员用户。

### 功能

- 自动检测系统环境（Node.js / Python / Git / npm）
- 缺失组件自动从国内镜像下载安装，多源自动切换
- 自动配置 npm（淘宝源）和 pip（清华源）
- 一键安装 Claude Code 和 Hermes Agent
- 支持配置自定义 API（第三方模型）或使用原生 Claude API
- 暗色主题 GUI，四步向导式安装

### 使用方式

```powershell
# 右键 install-agent.ps1 → 使用 PowerShell 运行
# 或在 PowerShell 中：
Set-ExecutionPolicy Bypass -Scope Process
.\install-agent.ps1
```

### 系统要求

- Windows 11（兼容 Windows 10）
- 管理员权限（静默安装组件需要）
- 网络连接
