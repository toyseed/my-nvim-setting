#!/usr/bin/env bash
set -euo pipefail

# Headless plugin and tool synchronization helper.
# Usage:
#   ./scripts/sync-tools.sh           # Restore pinned versions from lazy-lock.json (or sync if missing)
#   ./scripts/sync-tools.sh --update  # Update plugins to latest matching specs and refresh lazy-lock.json

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCKFILE="$REPO_DIR/nvim/lazy-lock.json"
UPDATE_MODE=false

for arg in "$@"; do
  case "$arg" in
    --update) UPDATE_MODE=true ;;
    *)
      echo "[ERROR] Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

log() { printf "\033[1;34m[sync]\033[0m %s\n" "$*"; }
ok()  { printf "\033[1;32m[ ok ]\033[0m %s\n" "$*"; }

if ! command -v nvim >/dev/null 2>&1; then
  echo "[ERROR] nvim is not in PATH." >&2
  exit 1
fi

if [[ "$UPDATE_MODE" == true ]] || [[ ! -f "$LOCKFILE" ]]; then
  log "Synchronizing Neovim plugins via lazy.nvim (Lazy! sync)..."
  nvim --headless "+Lazy! sync" +qa
else
  log "Restoring pinned Neovim plugins from lazy-lock.json (Lazy! restore)..."
  nvim --headless "+Lazy! restore" +qa
fi
ok "lazy.nvim plugins synchronized."

log "Installing/updating Mason tools (LSPs, formatters, linters, debuggers)..."
nvim --headless -c "MasonToolsInstallSync" -c "qa" || {
  echo "[WARN] MasonToolsInstallSync returned non-zero (some optional language tools may need runtime dependencies like ruby/python/node). Run :Mason inside Neovim to inspect."
}
ok "Mason tool sync step finished."

if command -v tree-sitter >/dev/null 2>&1; then
  log "Ensuring Treesitter parsers are installed..."
  nvim --headless -c 'lua local ts = require("nvim-treesitter"); local installed = {}; for _, l in ipairs(ts.get_installed()) do installed[l] = true end; local missing = {}; for _, l in ipairs(_G.ide_treesitter_parsers or {}) do if not installed[l] then table.insert(missing, l) end end; if #missing > 0 then ts.install(missing):wait(300000) end' -c "qa"
  ok "Treesitter parsers are up to date."
fi
