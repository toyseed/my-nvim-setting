# Neovim IDE Setup (macOS)

**한국어** | [English](README.md) | [실전 사용 가이드](IDE_GUIDE.md)

macOS 환경에서 개발자용 IDE로 사용하기 위한 **재실행 가능하고 다른 Mac에서도 그대로 재현 가능한** 모듈형 Neovim 설정 저장소입니다.

- **대상 OS**: macOS (Homebrew + `Brewfile`)
- **지원 언어 스택**: TypeScript / JavaScript / React / Vue / Web (HTML, CSS, JSON, Tailwind), Python, Ruby, Dart (+ Lua, YAML, Markdown)
- **플러그인 아키텍처**: `lazy.nvim` 기반 직접 구성 모듈형 (`nvim/lazy-lock.json`으로 플러그인 커밋 고정)
- **검증 환경**: Neovim `0.12+` (`0.13.0` 검증, `vim.lsp.config` / `vim.lsp.enable` 네이티브 API 기반)

---

## 빠른 시작 (새 Mac에서 그대로 재현하기)

### 1. 사전 준비
- [Homebrew](https://brew.sh/) 설치
- 개발 언어 런타임 설치 (필요한 스택에 따라 `node`/`npm`, `python3`, `ruby`, `dart` — `nvm`, `pyenv`/`uv`, `rbenv`/`mise` 등 권장)

### 2. 저장소 복제 및 설치 스크립트 실행

```bash
git clone https://github.com/toyseed/my-nvim-setting.git ~/Developer/Settings/nvim
cd ~/Developer/Settings/nvim
./install.sh
```

`./install.sh`는 **멱등성(idempotent)**을 보장하므로 몇 번을 다시 실행해도 안전합니다.
1. `Brewfile` 기반으로 누락된 CLI 도구(`neovim`, `git`, `ripgrep`, `fd`, `fzf`, `lazygit`, `tree-sitter-cli`, `im-select`) 및 `JetBrainsMono Nerd Font` 설치
2. 기존 `~/.config/nvim`이 있으면 `~/.config/nvim.backup.<타임스탬프>`로 안전 백업 후 `~/.config/nvim -> <현재폴더>/nvim` 심볼릭 링크 연결
3. `nvim/lazy-lock.json`을 기준으로 동일한 플러그인 버전 복원(`Lazy! restore`) 및 Mason 도구 자동 설치
4. `./scripts/doctor.sh`로 설치 상태 및 Neovim 헤드리스 기동 오류 검증

### 3. 터미널 폰트 설정
아이콘과 상태바 기호가 깨지지 않도록 사용 중인 터미널(iTerm2, Ghostty, Warp, Kitty, Terminal.app 등)의 폰트를 **`JetBrainsMono Nerd Font`**로 지정한 뒤 `nvim`을 실행하세요.

---

## 설치 스크립트 옵션 및 유지보수

```bash
# 전체 설치 / 재현 (기본값)
./install.sh

# Homebrew 단계를 건너뛰고 심볼릭 링크 + 플러그인 동기화만 실행
./install.sh --skip-brew

# 심볼릭 링크만 연결하고 플러그인 동기화 건너뛰기
./install.sh --skip-brew --skip-sync

# 플러그인을 최신 버전으로 업데이트하고 nvim/lazy-lock.json 갱신
./install.sh --update

# 환경·심볼릭 링크·CLI 도구·Neovim 기동 상태만 점검
./scripts/doctor.sh
```

> **다른 컴퓨터와 설정 동기화하기**
> 1. 설정을 수정하거나 `./install.sh --update`로 플러그인을 업데이트합니다.
> 2. 변경된 파일과 **`nvim/lazy-lock.json`**을 함께 Git 커밋·푸시합니다.
> 3. 다른 Mac에서 `git pull && ./install.sh`를 실행하면 동일한 설정과 플러그인 버전이 그대로 재현됩니다.

---

## 디렉터리 구조

```text
.
├── README.md                  # 영문 설치·재현 가이드 및 단축키 문서
├── README.ko.md               # 한국어 설치·재현 가이드 및 단축키 문서
├── IDE_GUIDE.md               # IDE 실전 사용 가이드 및 전체 플러그인 매뉴얼
├── Brewfile                   # macOS 필수 CLI 도구 및 Nerd Font 선언
├── install.sh                 # 멱등성 보장 원클릭 설치/재설치 스크립트
├── scripts/
│   ├── doctor.sh              # 환경/링크/도구/Neovim 부팅 무결성 검증
│   └── sync-tools.sh          # lazy.nvim 복원 및 Mason 헤드리스 동기화
└── nvim/                      # ~/.config/nvim 심볼릭 링크 대상
    ├── init.lua               # 진입점 (Leader = Space)
    ├── lazy-lock.json         # 플러그인 정확한 버전 고정
    └── lua/
        ├── config/
        │   ├── options.lua    # 에디터 기본 옵션
        │   ├── keymaps.lua    # 공통 키맵
        │   ├── autocmds.lua   # 파일타입별 들여쓰기 등 오토커맨드
        │   └── lazy.lua       # lazy.nvim 부트스트랩
        └── plugins/
            ├── ui.lua         # Catppuccin, Lualine, Bufferline, Dropbar, Snacks, Smear-Cursor, Which-Key
            ├── editor.lua     # Neo-tree, Telescope, Trouble, Todo, Flash, Visual-Multi, Surround, Autopairs, im-select
            ├── treesitter.lua # nvim-treesitter (main), autotag
            ├── git.lua        # Gitsigns, Diffview, Lazygit
            ├── lsp.lua        # Mason, nvim-lspconfig, tiny-code-action, inc-rename, goto-preview, lazydev
            ├── completion.lua # blink.cmp (super-tab + <C-y>) + friendly-snippets
            ├── formatting.lua # conform.nvim + nvim-lint
            ├── markdown.lua   # render-markdown.nvim + markdown-preview.nvim
            ├── ai.lua         # instant-mate.nvim (읽기 전용 AI Q&A 사이드 패널)
            ├── dap.lua        # nvim-dap + dap-ui (JS/TS, Python, Ruby, Dart)
            └── test.lua       # neotest (Vitest/Jest, Pytest, RSpec/Minitest, Dart)
```

---

## 언어별 IDE 툴체인

| 언어 / 스택 | LSP | 포매터 (`conform.nvim`) | 린터 | 디버거 (`nvim-dap`) | 테스트 (`neotest`) |
|---|---|---|---|---|---|
| **TS / JS / React / Vue / Web** | `vtsls`, `vue_ls`, `html`, `cssls`, `jsonls`, `tailwindcss`, `eslint` | `prettierd` / `prettier` | `eslint` LSP | `js-debug-adapter` | `vitest`, `jest` |
| **Python** | `basedpyright`, `ruff` | `ruff_organize_imports`, `ruff_format` | `ruff` LSP | `debugpy` | `pytest` |
| **Ruby** | `ruby_lsp` | `rubocop` | `rubocop` | `rdbg` | `rspec`, `minitest` |
| **Dart** | `dartls` (Dart SDK) | `dart_format` | `dartls` LSP | `dart debug_adapter` | `dart test` (`neotest-dart`) |
| **Lua / Docs** | `lua_ls`, `marksman` | `stylua` | — | — | — |

### 언어별 참고 사항
- **Mason 우선순위 (`PATH = "append"`)**: 프로젝트의 로컬 가상환경(`venv`, `rbenv`/`mise`, `nvm`)에 설치된 도구를 우선 사용하고, 없을 때 Mason이 설치한 도구를 자동으로 폴백합니다.
- **Ruby 디버깅 (`rdbg`)**: Ruby 프로젝트에서 디버거를 사용하려면 `debug` gem이 필요합니다 (`gem install debug` 또는 `Gemfile`에 `gem "debug"` 추가).
- **Python 테스트 (`pytest`)**: 프로젝트 가상환경(`venv`)이 활성화된 터미널에서 `nvim`을 실행하면 해당 환경의 `pytest`와 패키지를 자동으로 인식합니다.
- **Dart 툴체인 (`dart`)**: `dartls`, `dart format`, `dart debug_adapter`, `dart test`가 모두 Dart SDK에 내장되어 있어 `PATH`에 `dart`만 있으면 별도 Mason 패키지 없이 바로 동작합니다.

---

## 주요 단축키 치트시트 (`<Leader>` = `Space`)

`Space`를 누르고 잠시 기다리면 `which-key` 팝업으로 전체 키맵을 확인할 수 있습니다.

### 탐색 · 검색 · 창/버퍼
| 단축키 | 동작 |
|---|---|
| `<leader>e` / `<leader>E` | 파일 탐색기(Neo-tree) 토글 / 포커스 |
| `<leader><space>` / `<leader>ff` | 파일 찾기 (Telescope) |
| `<leader>fg` / `<leader>fw` | 프로젝트 전체 문자열 검색 / 커서 단어 검색 |
| `<leader>fb` / `<leader>fr` | 열린 버퍼 찾기 / 최근 파일 |
| `<leader>fs` / `<leader>fS` | 현재 파일 심볼 / 워크스페이스 심볼 검색 |
| `<C-h/j/k/l>` | 창 이동 |
| `<leader>sz` | 현재 분할 창 최대화 / 복원 토글 |
| `<S-h>` / `<S-l>` | 이전 / 다음 버퍼 |
| `<leader>bd` / `<leader>bo` | 현재 버퍼 닫기 / 다른 버퍼 모두 닫기 |
| `s` / `S` | 화면 내 즉시 점프 / Treesitter 노드 선택 (`flash.nvim`) |
| `<C-n>` | 멀티커서 — 같은 단어 추가 선택 (`vim-visual-multi`) |
| `<leader>ua` | 자동저장 ON/OFF 토글 |
| `<C-/>` | 내장 터미널 토글 |

### 코드 · LSP · 포매팅 · Markdown
| 단축키 | 동작 |
|---|---|
| `gd` / `gD` | 정의로 이동 / 선언으로 이동 |
| `gr` / `gI` / `gy` | 참조 찾기 / 구현으로 이동 / 타입 정의 |
| `gpd` / `gpr` / `gpi` | 정의 / 참조 / 구현 플로팅 창 미리보기 (`goto-preview`) |
| `K` / `gK` | 호버 문서 / 시그니처 도움말 |
| `<leader>ca` / `<leader>cr` | 코드 액션 diff 미리보기 (`tiny-code-action`) / 실시간 인라인 심볼 이름 변경 (`inc-rename`) |
| `<leader>cf` / `<leader>uf` | 수동 포맷 / 저장 시 자동 포맷 토글 |
| `<leader>ub` | 라이트/다크 테마 토글 (Catppuccin Latte / Mocha) |
| `<leader>ci` | Inlay Hints 토글 |
| `[d` / `]d` / `<leader>xx` | 이전·다음 진단 이동 / Trouble 진단 패널 |
| `<leader>cs` | 심볼 아웃라인 (Trouble) |
| `<leader>cI` / `<leader>cO` | 호출 계층 Incoming / Outgoing calls (Trouble) |
| `<leader>;` / `[;` / `];` | 상단 Breadcrumbs 심볼 피커 / 컨텍스트 시작 / 다음 컨텍스트 (`dropbar.nvim`) |
| `<leader>um` / `<leader>cp` | Markdown 인버퍼 렌더링 토글 / 브라우저 라이브 프리뷰 |
| `<leader>cm` / `<leader>l` | Mason 도구 관리자 / Lazy 플러그인 관리자 |

### 자동완성 (`blink.cmp`, Insert 모드)
| 단축키 | 동작 |
|---|---|
| `<Tab>` / `<C-y>` | 자동완성 항목 확정 (`<Tab>`은 스니펫 다음 입력 칸 점프 겸용) |
| `<CR>` | 항상 일반 줄바꿈 (팝업 항목 자동 확정 안 함) |
| `<C-n>` / `<C-p>` (`↓` / `↑`) | 다음 / 이전 후보 선택 |
| `<S-Tab>` | 스니펫 이전 입력 칸 점프 |
| `<C-space>` / `<C-e>` | 메뉴 열기·문서 토글 / 자동완성 취소 및 닫기 |

### AI · 코딩 에이전트 연동
| 단축키 | 동작 |
|---|---|
| `<leader>im` / `<leader>iM` / `<leader>iq` | InstantMate AI Q&A 패널 열기·포커스 / 에이전트 선택 / 세션 닫기 (`instant-mate.nvim`) |
| `<leader>ay` | 현재 위치 `@상대경로:줄번호` (Visual 모드: `:시작-끝`) 클립보드 복사 |

### Git
| 단축키 | 동작 |
|---|---|
| `<leader>gg` / `<leader>gl` | Lazygit 열기 / 커밋 로그 |
| `<leader>gd` / `<leader>gD` | Diffview 열기 / 닫기 |
| `<leader>gH` / `<leader>gL` | 현재 파일 히스토리 / 저장소 히스토리 |
| `]h` / `[h` | 다음 / 이전 Hunk 이동 |
| `<leader>ghs` / `<leader>ghr` / `<leader>ghp` | Hunk 스테이징 / 리셋 / 인라인 미리보기 |
| `<leader>gb` / `<leader>gB` | 현재 줄 Blame 상세 / 인라인 Blame 토글 |

### 디버깅 (DAP) & 테스트 (Neotest)
| 단축키 | 동작 |
|---|---|
| `<leader>db` / `<leader>dB` | 브레이크포인트 토글 / 조건부 브레이크포인트 |
| `<leader>dc` (`<F5>`) | 디버그 시작 / 계속 |
| `<leader>do` (`<F10>`) / `<leader>di` (`<F11>`) / `<leader>dO` (`<F12>`) | Step Over / Step Into / Step Out |
| `<leader>du` / `<leader>de` / `<leader>dt` | DAP UI 토글 / 표현식 평가 / 디버그 종료 |
| `<leader>tn` / `<leader>tf` / `<leader>ta` | 가장 가까운 테스트 / 현재 파일 / 전체 테스트 실행 |
| `<leader>td` | 가장 가까운 테스트를 디버거(DAP)로 실행 |
| `<leader>ts` / `<leader>to` | 테스트 요약 패널 / 테스트 출력 보기 |

---

## 커스터마이징 팁

- **테마 변경**: macOS 라이트/다크 모드를 자동 감지해 전환됩니다(라이트: `Catppuccin Latte`, 다크: `Catppuccin Mocha`). 필요 시 `<leader>ub`로 수동 전환하거나 `nvim/lua/plugins/ui.lua`의 `background` / `flavour`를 수정하세요.
- **언어 추가**: `nvim/lua/plugins/lsp.lua`(LSP), `treesitter.lua`(파서), `formatting.lua`(포매터)에 항목을 추가한 뒤 `./scripts/sync-tools.sh`를 실행하세요.
