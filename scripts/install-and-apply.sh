#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="0.89.0"
APPLY_ONLY=false
APPLY_MCP=false
MAX_IMAGE_DIM=1120

usage() {
  cat <<'EOF'
Usage: ./scripts/install-and-apply.sh [options]

Options:
  --version <ver>   cua-driver release version to install (default: 0.89.0)
  --apply-only      Skip binary install/upgrade; only apply L1 config & runtime tuning
  --apply-mcp       Merge Packed MCP cua-driver block into ~/.gemini/config/mcp_config.json
  -h, --help        Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version)
      [[ $# -ge 2 ]] || { echo "Missing value for --version" >&2; exit 1; }
      VERSION="$2"
      shift 2
      ;;
    --apply-only)
      APPLY_ONLY=true
      shift
      ;;
    --apply-mcp)
      APPLY_MCP=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

install_from_github_release() {
  local tag="cua-driver-rs-v${VERSION}"
  local base_url="https://github.com/trycua/cua/releases/download/${tag}"
  local raw_url="https://raw.githubusercontent.com/trycua/cua/${tag}/libs/cua-driver/scripts"
  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' RETURN

  echo "==> Downloading installer scripts from GitHub ${tag} (bypassing cua.ai)..."
  curl -fsSL "${base_url}/_install-rust.sh" -o "${tmp_dir}/_install-rust.sh"
  curl -fsSL "${base_url}/_install-common.sh" -o "${tmp_dir}/_install-common.sh" 2>/dev/null \
    || curl -fsSL "${raw_url}/_install-common.sh" -o "${tmp_dir}/_install-common.sh"
  chmod +x "${tmp_dir}/_install-rust.sh"

  echo "==> Running official installer for ${VERSION}..."
  CUA_DRIVER_RS_VERSION="${VERSION}" CUA_DRIVER_NO_CONNECT=1 CUA_DRIVER_NO_TEST=1 bash "${tmp_dir}/_install-rust.sh"
}

apply_config() {
  mkdir -p "${HOME}/.cua-driver"
  cp "${REPO_DIR}/config/cua-driver.config.json" "${HOME}/.cua-driver/config.json"
  echo "==> Applied ${HOME}/.cua-driver/config.json"
}

apply_mcp_config() {
  local target="${HOME}/.gemini/config/mcp_config.json"
  mkdir -p "$(dirname "${target}")"
  python3 - "${REPO_DIR}/config/mcp-cua-driver.json" "${target}" "${HOME}" <<'PY'
import json, os, sys

src_path, dst_path, home_dir = sys.argv[1], sys.argv[2], sys.argv[3]
with open(src_path, "r", encoding="utf-8") as f:
    block = json.load(f)

entry = block["cua-driver"]
entry["command"] = entry["command"].replace("${HOME}", home_dir)

data = {"mcpServers": {}}
if os.path.exists(dst_path):
    with open(dst_path, "r", encoding="utf-8") as f:
        data = json.load(f)
    if "mcpServers" not in data or not isinstance(data["mcpServers"], dict):
        data["mcpServers"] = {}

data["mcpServers"]["cua-driver"] = entry

tmp_path = dst_path + ".tmp"
with open(tmp_path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
os.replace(tmp_path, dst_path)
print(f"==> Merged cua-driver Packed MCP into {dst_path}")
PY
}

apply_runtime_tuning() {
  local bin="${HOME}/.local/bin/cua-driver"
  if [[ ! -x "${bin}" ]]; then
    echo "WARN: ${bin} not found or not executable; skipping runtime tuning" >&2
    return 0
  fi
  echo "==> Installed version: $("${bin}" --version 2>&1 || true)"
  if "${bin}" call set_config "{\"max_image_dimension\":${MAX_IMAGE_DIM}}" >/dev/null 2>&1; then
    echo "==> Applied runtime max_image_dimension=${MAX_IMAGE_DIM}"
  else
    echo "INFO: Daemon not running (persistent config in ~/.cua-driver/config.json will take effect on next start)"
  fi
}

if [[ "${APPLY_ONLY}" == "false" ]]; then
  install_from_github_release
fi

apply_config

if [[ "${APPLY_MCP}" == "true" ]]; then
  apply_mcp_config
fi

apply_runtime_tuning
echo "==> Done."
