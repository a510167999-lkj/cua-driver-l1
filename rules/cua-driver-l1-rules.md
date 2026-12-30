# 本地浏览器隔离与 cua-driver L1 极速路由规则（macOS）

以下规则用于写入 `~/.gemini/config/GEMINI.md`（全局规则），与 `cua-driver >= 0.89.0` Packed MCP 配套使用：

1. **路由优先级**：
   - 凡需调用浏览器（网页访问、Web 应用交互、UI 验收与截图），优先使用本机 `Microsoft Edge`（`com.microsoft.edgemac`）配合 `cua-driver` 后台无焦点控制；
   - 仅在云端无桌面 Linux 或纯批量离线脚本渲染时用 Playwright `chrome-headless-shell` 兜底。
2. **默认独立进程 / 专属工作区隔离**：
   - Packed MCP `browser` 优先直接传 `profile: "isolated"`（一次性隔离实例）或 `profile: "isolated:agy-edge"`（跨任务持久化 Agent 专属工作区/登录态），无需 `--grant existing-profile`；
   - 若走 CLI，则调用 `cua-driver call browser_prepare '{"session":"<s_id>","allow_launch":true,"profile":{"mode":"isolated_new"}}'`（持久化用 `{"mode":"isolated_named","name":"agy-edge"}`；禁传用户主 Edge `pid`）；
   - 绑定返回的独立进程后经 Packed MCP `browser`（单次批量 `steps`：`eval`/`cdp`/`tab`/`wait`）或 CLI `get_browser_state` + `browser_cdp` 后台操作，结束必调 `end_session` 自动回收该独立进程，严禁 `pkill`/`killall "Microsoft Edge"`。
3. **复用主登录态时的独立窗口隔离**：
   - 仅在确需复用用户主 Edge 已登录态时，经 `cua-driver call launch_app '{"bundle_id":"com.microsoft.edgemac","creates_new_application_instance":true,"additional_arguments":["--new-window","about:blank"]}'` 前后 diff `list_windows` 锁定新建专属 `window_id`，仅操作该自建窗口/标签并在收尾时仅关闭自建项；
   - 严禁触碰、导航覆盖、切换或关闭用户任何既有已打开标签与窗口，严禁 `open` / `osascript activate` 抢焦。
4. **L1 极速执行与快模型拆档（降回合提速）**：
   - **快模型代跑 GUI**：主会话运行重思考模型且需执行 ≥2 步 GUI/浏览器交互时，通过 `define_subagent`（开 `EnableWriteTools` + `EnableMCPTools`）+ `invoke_subagent(..., Model: "flash")`（或 `Gemini Carbon (Medium)`）专跑 `cua-driver` 闭环；
   - **批处理下沉**：禁止“单次点击 → 单次截屏”回合循环；已知连续动作一律合并进 Packed MCP `computer`（`actions` + `wait_for`）/`browser`（单次批量 `steps`）或 CLI `run_steps`（单次最多 64 步，配 `observe: {}`）；
   - **窄观测与延迟截屏**：查前台窗口优先用零遍历的 `active_context`；中间读取默认 `include_screenshot: false` + `query` 定向过滤 + `since: "latest"` 增量 diff，仅在视觉验收或 AX 树缺失兜底时取图（默认 JPEG 78、`max_image_dimension=1120`，按需传 `max_width`）。
