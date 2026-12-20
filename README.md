# Neovim IDE Setup (macOS)

**English** | [한국어](README.ko.md) | [Full IDE Guide (KR)](IDE_GUIDE.md)

A **re-runnable, reproducible** modular Neovim IDE configuration repository designed for macOS development environments.

- **Target OS**: macOS (Homebrew + `Brewfile`)
- **Supported Language Stacks**: TypeScript / JavaScript / React / Vue / Web (HTML, CSS, JSON, Tailwind), Python, Ruby, Dart (+ Lua, YAML, Markdown)
- **Plugin Architecture**: Custom modular setup powered by `lazy.nvim` (plugin commits pinned via `nvim/lazy-lock.json`)
- **Verified Environment**: Neovim `0.12+` (verified on `0.13.0`, built on the native `vim.lsp.config` / `vim.lsp.enable` API)

---

## Quick Start (Reproduce on a New Mac)

### 1. Prerequisites
- Install [Homebrew](https://brew.sh/)
- Install the language runtimes you need (`node`/`npm`, `python3`, `ruby`, `dart` — version managers like `nvm`, `pyenv`/`uv`, `rbenv`/`mise` are recommended)

### 2. Clone the Repository and Run the Installer

```bash
git clone https://github.com/toyseed/my-nvim-setting.git ~/Developer/Settings/nvim
cd ~/Developer/Settings/nvim
./install.sh
```

`./install.sh` is **idempotent**, so it is safe to run multiple times:
1. Installs missing CLI tools (`neovim`, `git`, `ripgrep`, `fd`, `fzf`, `lazygit`, `tree-sitter-cli`, `im-select`) and `JetBrainsMono Nerd Font` from `Brewfile`.
2. Safely backs up any existing `~/.config/nvim` to `~/.config/nvim.backup.<timestamp>` and symlinks `~/.config/nvim -> <repo>/nvim`.
3. Restores exact pinned plugin versions from `nvim/lazy-lock.json` (`Lazy! restore`) and installs Mason tools and Treesitter parsers headlessly.
4. Runs `./scripts/doctor.sh` to verify the environment, symlinks, CLI dependencies, and zero-error headless Neovim startup.

### 3. Configure Your Terminal Font
Set your terminal emulator's font (iTerm2, Ghostty, Warp, Kitty, Terminal.app, etc.) to **`JetBrainsMono Nerd Font`** so file icons and statusline glyphs render properly, then launch `nvim`.

---

## Installer Options & Maintenance

```bash
# Full install / reproduction (default)
./install.sh

# Skip Homebrew and run only symlink + plugin/tool sync
./install.sh --skip-brew

# Create the symlink only and skip plugin/tool sync
./install.sh --skip-brew --skip-sync

# Update plugins to the latest versions and refresh nvim/lazy-lock.json
./install.sh --update

# Run diagnostics only (symlinks, CLI tools, runtimes, Neovim startup)
./scripts/doctor.sh
```

> **Syncing Across Machines**
> 1. Edit your configuration or run `./install.sh --update` to update plugins.
> 2. Commit and push your changes together with **`nvim/lazy-lock.json`**.
> 3. On another Mac, run `git pull && ./install.sh` to reproduce the exact same configuration and plugin versions.

---

## Directory Structure

```text
.
├── README.md                  # Installation, reproducibility guide, and keymap reference (English)
├── README.ko.md               # Installation, reproducibility guide, and keymap reference (Korean)
├── IDE_GUIDE.md               # Comprehensive hands-on IDE & plugin guide (Korean)
├── Brewfile                   # Required macOS CLI tools and Nerd Font declarations
├── install.sh                 # Idempotent one-click install/reinstall script
├── scripts/
│   ├── doctor.sh              # Verifies environment, symlinks, tools, and Neovim startup
│   └── sync-tools.sh          # Headless lazy.nvim restore, Mason sync, and Treesitter parsers
└── nvim/                      # Symlink target for ~/.config/nvim
    ├── init.lua               # Entry point (Leader = Space)
    ├── lazy-lock.json         # Pinned plugin versions for reproducibility
    └── lua/
        ├── config/
        │   ├── options.lua    # Core editor options
        │   ├── keymaps.lua    # Global keymaps
        │   ├── autocmds.lua   # Autocommands (e.g., filetype-specific indentation)
        │   └── lazy.lua       # lazy.nvim bootstrap
        └── plugins/
            ├── ui.lua         # Catppuccin, Lualine, Bufferline, Dropbar, Snacks, Smear-Cursor, Which-Key
            ├── editor.lua     # Neo-tree, Telescope, Trouble, Todo, Flash, Visual-Multi, Surround, Autopairs, im-select
            ├── treesitter.lua # nvim-treesitter (main), autotag
            ├── git.lua        # Gitsigns, Diffview, Lazygit
            ├── lsp.lua        # Mason, nvim-lspconfig, tiny-code-action, inc-rename, goto-preview, lazydev
            ├── completion.lua # blink.cmp (super-tab + <C-y>) + friendly-snippets
            ├── formatting.lua # conform.nvim + nvim-lint
            ├── markdown.lua   # render-markdown.nvim + markdown-preview.nvim
            ├── ai.lua         # instant-mate.nvim (ephemeral AI Q&A side panel)
            ├── dap.lua        # nvim-dap + dap-ui (JS/TS, Python, Ruby, Dart)
            └── test.lua       # neotest (Vitest/Jest, Pytest, RSpec/Minitest, Dart)
```

---

## Language Toolchains

| Language / Stack | LSP | Formatter (`conform.nvim`) | Linter | Debugger (`nvim-dap`) | Testing (`neotest`) |
|---|---|---|---|---|---|
| **TS / JS / React / Vue / Web** | `vtsls`, `vue_ls`, `html`, `cssls`, `jsonls`, `tailwindcss`, `eslint` | `prettierd` / `prettier` | `eslint` LSP | `js-debug-adapter` | `vitest`, `jest` |
| **Python** | `basedpyright`, `ruff` | `ruff_organize_imports`, `ruff_format` | `ruff` LSP | `debugpy` | `pytest` |
| **Ruby** | `ruby_lsp` | `rubocop` | `rubocop` | `rdbg` | `rspec`, `minitest` |
| **Dart** | `dartls` (Dart SDK) | `dart_format` | `dartls` LSP | `dart debug_adapter` | `dart test` (`neotest-dart`) |
| **Lua / Docs** | `lua_ls`, `marksman` | `stylua` | — | — | — |

### Language Notes
- **Mason PATH Priority (`PATH = "append"`)**: Tools installed in your project's local environment (`venv`, `rbenv`/`mise`, `nvm`) take precedence; Mason-installed binaries are automatically used as a fallback when absent.
- **Ruby Debugging (`rdbg`)**: Debugging Ruby projects requires the `debug` gem (`gem install debug` or add `gem "debug"` to your `Gemfile`).
- **Python Testing (`pytest`)**: Launch `nvim` from a terminal with your project's virtual environment (`venv`) activated so `pytest` and project packages are automatically detected.
- **Dart Toolchain (`dart`)**: `dartls`, `dart format`, `dart debug_adapter`, and `dart test` all come bundled with the Dart SDK (`dart` in `PATH`), so no separate Mason package is required.

---

## Keymap Cheatsheet (`<Leader>` = `Space`)

Press `Space` and pause briefly to view all available keymaps in the `which-key` popup.

### Navigation · Search · Windows & Buffers
| Keymap | Action |
|---|---|
| `<leader>e` / `<leader>E` | Toggle / Focus file explorer (Neo-tree) |
| `<leader><space>` / `<leader>ff` | Find files (Telescope) |
| `<leader>fg` / `<leader>fw` | Live grep across project / Grep word under cursor |
| `<leader>fb` / `<leader>fr` | Search open buffers / Recent files |
| `<leader>fs` / `<leader>fS` | Document symbols / Workspace symbols |
| `<C-h/j/k/l>` | Move between windows |
| `<leader>sz` | Toggle split zoom (maximize/restore) |
| `<S-h>` / `<S-l>` | Previous / Next buffer |
| `<leader>bd` / `<leader>bo` | Delete current buffer / Close all other buffers |
| `s` / `S` | Fast label jump / Treesitter node selection (`flash.nvim`) |
| `<C-n>` | Multi-cursor select next occurrence (`vim-visual-multi`) |
| `<leader>ua` | Toggle auto-save |
| `<C-/>` | Toggle built-in terminal |

### Code · LSP · Formatting · Markdown
| Keymap | Action |
|---|---|
| `gd` / `gD` | Go to definition / Go to declaration |
| `gr` / `gI` / `gy` | Find references / Go to implementation / Type definition |
| `gpd` / `gpr` / `gpi` | Preview definition / references / implementation in floating window (`goto-preview`) |
| `K` / `gK` | Hover documentation / Signature help |
| `<leader>ca` / `<leader>cr` | Code actions with diff preview (`tiny-code-action`) / Live inline rename (`inc-rename`) |
| `<leader>cf` / `<leader>uf` | Format buffer / Toggle format-on-save |
| `<leader>ub` | Toggle light/dark theme (Catppuccin Latte / Mocha) |
| `<leader>ci` | Toggle inlay hints |
| `[d` / `]d` / `<leader>xx` | Previous/Next diagnostic / Trouble diagnostics panel |
| `<leader>cs` | Symbol outline (Trouble) |
| `<leader>cI` / `<leader>cO` | Incoming / Outgoing call hierarchy (Trouble) |
| `<leader>;` / `[;` / `];` | Winbar breadcrumbs picker / Context start / Next context (`dropbar.nvim`) |
| `<leader>um` / `<leader>cp` | Toggle in-buffer Markdown rendering / Live browser Markdown preview |
| `<leader>cm` / `<leader>l` | Open Mason / Open Lazy plugin manager |

### Completion (`blink.cmp`, Insert mode)
| Keymap | Action |
|---|---|
| `<Tab>` / `<C-y>` | Accept completion item (`<Tab>` also jumps forward in snippets) |
| `<CR>` | Always insert newline (never accepts popup automatically) |
| `<C-n>` / `<C-p>` (`↓` / `↑`) | Next / Previous completion item |
| `<S-Tab>` | Jump backward in snippets |
| `<C-space>` / `<C-e>` | Open menu or toggle docs / Cancel and close menu |

### AI & Coding Agent
| Keymap | Action |
|---|---|
| `<leader>im` / `<leader>iM` / `<leader>iq` | Open/focus InstantMate Q&A panel / Select agent / Close session (`instant-mate.nvim`) |
| `<leader>ay` | Copy `@relative/path:line` (or `:start-end` in visual mode) to clipboard |

### Git
| Keymap | Action |
|---|---|
| `<leader>gg` / `<leader>gl` | Open Lazygit / Commit log |
| `<leader>gd` / `<leader>gD` | Open / Close Diffview |
| `<leader>gH` / `<leader>gL` | Current file history / Repository history |
| `]h` / `[h` | Next / Previous hunk |
| `<leader>ghs` / `<leader>ghr` / `<leader>ghp` | Stage hunk / Reset hunk / Preview hunk inline |
| `<leader>gb` / `<leader>gB` | Detailed line blame / Toggle inline blame |

### Debugging (DAP) & Testing (Neotest)
| Keymap | Action |
|---|---|
| `<leader>db` / `<leader>dB` | Toggle breakpoint / Conditional breakpoint |
| `<leader>dc` (`<F5>`) | Start / Continue debugging |
| `<leader>do` (`<F10>`) / `<leader>di` (`<F11>`) / `<leader>dO` (`<F12>`) | Step Over / Step Into / Step Out |
| `<leader>du` / `<leader>de` / `<leader>dt` | Toggle DAP UI / Evaluate expression / Terminate session |
| `<leader>tn` / `<leader>tf` / `<leader>ta` | Run nearest test / Current file / All tests |
| `<leader>td` | Debug nearest test (DAP) |
| `<leader>ts` / `<leader>to` | Toggle test summary panel / Show test output |

---

## Customization Tips

- **Change Theme**: Automatically syncs with macOS Light/Dark mode (`Catppuccin Latte` for light, `Catppuccin Mocha` for dark). Press `<leader>ub` to toggle manually at any time, or edit `background` / `flavour` in `nvim/lua/plugins/ui.lua`.
- **Add Languages**: Add entries to `nvim/lua/plugins/lsp.lua` (LSP), `nvim/lua/plugins/treesitter.lua` (parsers), and `nvim/lua/plugins/formatting.lua` (formatters), then run `./scripts/sync-tools.sh`.
