#!/usr/bin/env bash
set -euo pipefail

# Verifies that the macOS Neovim IDE setup is healthy and reproducible.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_SRC="$REPO_DIR/nvim"
CONFIG_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}"
NVIM_DEST="$CONFIG_ROOT/nvim"

FAILURES=0

pass() { printf "\033[1;32m  ✓\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m  !\033[0m %s\n" "$*"; }
fail() { printf "\033[1;31m  ✗\033[0m %s\n" "$*"; FAILURES=$((FAILURES + 1)); }

echo "=== Neovim IDE Doctor ==="

echo ""
echo "[1/4] Symlink & Repository Integrity"
if [[ -L "$NVIM_DEST" && "$(readlink "$NVIM_DEST")" == "$NVIM_SRC" ]]; then
  pass "$NVIM_DEST -> $NVIM_SRC"
else
  fail "$NVIM_DEST is not linked to $NVIM_SRC"
fi

if [[ -f "$NVIM_SRC/lazy-lock.json" ]]; then
  pass "lazy-lock.json present (reproducible plugin versions)"
else
  warn "lazy-lock.json not yet generated (run ./scripts/sync-tools.sh)"
fi

echo ""
echo "[2/4] Core CLI Dependencies"
for cmd in nvim git rg fd fzf lazygit tree-sitter im-select; do
  if command -v "$cmd" >/dev/null 2>&1; then
    pass "$cmd ($(command -v "$cmd"))"
  else
    fail "$cmd is missing (run: brew bundle --file=$REPO_DIR/Brewfile)"
  fi
done

echo ""
echo "[3/4] Language Runtimes (TS/JS, Python, Ruby, Dart)"
for cmd in node npm python3 ruby dart; do
  if command -v "$cmd" >/dev/null 2>&1; then
    pass "$cmd ($(command -v "$cmd"))"
  else
    warn "$cmd not found in PATH (needed for that language's LSP/debugger/tests)"
  fi
done

echo ""
echo "[4/4] Neovim Headless Startup Check"
if command -v nvim >/dev/null 2>&1; then
  NVIM_VER="$(nvim --version | head -n 1)"
  pass "Neovim version: $NVIM_VER"
  STARTUP_ERR="$(nvim --headless -c 'lua if vim.v.errmsg ~= "" then io.stderr:write(vim.v.errmsg .. "\n") os.exit(1) end' -c 'qa' 2>&1 || true)"
  if [[ -z "$STARTUP_ERR" ]]; then
    pass "Headless startup completed with zero errors"
  else
    fail "Headless startup reported output/errors:"
    echo "$STARTUP_ERR" | sed 's/^/      /'
  fi
else
  fail "Cannot run startup check because nvim is missing"
fi

echo ""
if [[ "$FAILURES" -eq 0 ]]; then
  printf "\033[1;32mAll required checks passed.\033[0m\n"
  exit 0
else
  printf "\033[1;31m%d check(s) failed.\033[0m\n" "$FAILURES"
  exit 1
fi
