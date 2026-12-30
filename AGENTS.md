# AGENTS.md — cua-driver-l1

- **定位**：本机 `cua-driver` L1 提速配置、Packed MCP 配置块、全局编排规则与 GitHub Release 直拉安装脚本的私人维护仓库（跨 macOS / Linux / Windows）。
- **边界**：底层二进制（macOS `/Applications/CuaDriver.app`、Windows `%LOCALAPPDATA%\Programs\Cua\cua-driver\bin\cua-driver.exe`）均为官方签名版（`trycua/cua`），本仓库不托管第三方二进制与机器态隐私文件（如 `~/.cua-driver/.telemetry_id`、`*.lock`）。
- **修改同步约定**：
  1. 调整 `~/.cua-driver/config.json` 或 `~/.gemini/config/mcp_config.json` 中的 `cua-driver` 段后，同步更新 `config/` 并推送 `main`。
  2. 升级 `cua-driver` 版本时，同步更新 `scripts/install-and-apply.sh`、`scripts/install-and-apply.ps1` 与 `README.md` 中的默认版本，并分别校验 `bash -n scripts/install-and-apply.sh` 与 PowerShell 语法解析。
