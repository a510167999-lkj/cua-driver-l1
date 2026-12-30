# cua-driver-l1

本机 `cua-driver` 的 **L1 提速配置、Packed MCP 接入、全局路由规则与一键部署脚本**（基于官方签名版 `trycua/cua` `cua-driver 0.89.0`，未修改上游 Rust 源码，支持 macOS / Linux / Windows）。

## 包含内容

- `config/cua-driver.config.json`：`~/.cua-driver/config.json` 持久化调优配置
  - `image.format = "jpeg"`、`image.quality = 78`（大幅压缩截图载荷）
  - `max_image_dimension = 1120`（`0.89.0` 启动时直接从 `config.json` 读取，裸 `mcp` 与 `serve` 均永久生效，不再回退默认 `1568`）
  - `get_window_state.timeout_ms = 800`（收紧 AX / UIA 遍历超时）
  - `cursor.badges = "off"`（清理 `0.89.0` 已移除的 `float` / `halo` / `motion` / `rotate` 废弃键）
  - `telemetry_enabled = false`（关闭默认遥测上报）
- `config/mcp-cua-driver.json` / `config/mcp-cua-driver.windows.json`：`0.89.0` 精简 3 工具 **Packed MCP** 配置块（仅暴露 `apps` / `computer` / `browser`，启用 `--no-overlay` 彻底关闭虚拟光标悬浮层并默认 JPEG 78）
- `rules/cua-driver-l1-rules.md`（macOS）与 `rules/cua-driver-l1-rules.windows.md`（Windows）：写入全局 `GEMINI.md` 的浏览器隔离与 L1 极速路由契约（适配 `0.89.0` 原生 `profile: "isolated"`、`computer.actions`/`wait_for`、`run_steps` 64 步批处理与 `active_context`）
- `scripts/install-and-apply.sh`（macOS / Linux）与 `scripts/install-and-apply.ps1`（Windows）：绕过 `cua.ai` 代理超时，直拉 GitHub Release (`trycua/cua` `cua-driver-rs-v<ver>`) 与对应 Tag 公共模块安装官方签名版并应用全部 L1 配置

## 快速使用

### macOS / Linux

仅应用本地 L1 配置：

```bash
./scripts/install-and-apply.sh --apply-only
```

同时合并 Packed MCP 配置到 `~/.gemini/config/mcp_config.json`：

```bash
./scripts/install-and-apply.sh --apply-only --apply-mcp
```

全新机器或升级版本（从 GitHub Release 拉取官方签名版并全量应用）：

```bash
./scripts/install-and-apply.sh --version 0.89.0 --apply-mcp
```

### Windows (PowerShell)

仅应用本地 L1 配置并合并 Packed MCP 到 `%USERPROFILE%\.gemini\config\mcp_config.json`：

```powershell
.\scripts\install-and-apply.ps1 -ApplyOnly -ApplyMcp
```

全新机器或升级版本（从 GitHub Release 拉取官方签名版并全量应用）：

```powershell
.\scripts\install-and-apply.ps1 -Version 0.89.0 -ApplyMcp
```
