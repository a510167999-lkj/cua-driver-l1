# AGENTS.md — cua-driver-l1

- **定位**：本机 `cua-driver` L1 提速配置、Packed MCP 配置块、全局编排规则与 GitHub Release 直拉安装脚本的私人维护仓库。
- **边界**：底层 `/Applications/CuaDriver.app` 为官方签名版二进制（`trycua/cua`），本仓库不托管第三方二进制与机器态隐私文件（如 `~/.cua-driver/.telemetry_id`、`*.lock`）。
- **修改同步约定**：
  1. 调整 `~/.cua-driver/config.json` 或 `~/.gemini/config/mcp_config.json` 中的 `cua-driver` 段后，同步更新 `config/` 并推送 `main`。
  2. 升级 `cua-driver` 版本时，更新 `scripts/install-and-apply.sh` 中的默认 `VERSION` 并校验 `bash -n scripts/install-and-apply.sh`。
