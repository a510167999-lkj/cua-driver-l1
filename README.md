# cua-driver-l1

本机 `cua-driver` 的 **L1 提速配置、Packed MCP 接入、全局路由规则与一键部署脚本**（基于官方签名版 `trycua/cua` `cua-driver 0.86.0`，未修改上游 Rust 源码）。

## 包含内容

- `config/cua-driver.config.json`：`~/.cua-driver/config.json` 持久化调优配置
  - `image.format = "jpeg"`、`image.quality = 78`（大幅压缩截图载荷）
  - `get_window_state.timeout_ms = 800`（收紧 AX 遍历超时）
  - `cursor.motion.timing = "native"`，关闭 `badges` / `float` / `halo` / `rotate` 动画与重绘开销
- `config/mcp-cua-driver.json`：`0.86.0` 精简 3 工具 **Packed MCP** 配置块（仅暴露 `apps` / `computer` / `browser`，关闭多余光标动画并默认 JPEG 78）
- `rules/cua-driver-l1-rules.md`：写入 `~/.gemini/config/GEMINI.md` 的浏览器隔离与 L1 极速路由契约（快模型子代理代跑、`steps`/`run_script` 批处理下沉、`include_screenshot: false` + `query` 窄观测）
- `scripts/install-and-apply.sh`：绕过 `cua.ai` 代理超时，直拉 GitHub Release (`trycua/cua` `cua-driver-rs-v<ver>`) 安装官方签名版并应用全部 L1 配置

## 快速使用

仅应用本地 L1 配置与运行时 `max_image_dimension=1120`：

```bash
./scripts/install-and-apply.sh --apply-only
```

同时合并 Packed MCP 配置到 `~/.gemini/config/mcp_config.json`：

```bash
./scripts/install-and-apply.sh --apply-only --apply-mcp
```

全新机器或升级版本（从 GitHub Release 拉取官方签名版并全量应用）：

```bash
./scripts/install-and-apply.sh --version 0.86.0 --apply-mcp
```
