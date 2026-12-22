# Neovim IDE 실전 사용 가이드

현재 저장소(`my-nvim-setting`)에 구성된 Neovim을 **개발자용 IDE**로 능숙하게 활용하기 위한 **핵심 Vim 단축키**와 **설치된 모든 플러그인 사용법**을 정리한 문서입니다.

- **Leader 키**: `<Space>` (`<leader>`로 표기)
- **단축키 힌트**: Normal 모드에서 `<Space>`(또는 `g`, `[`, `]`)를 누르고 잠시 기다리면 **`which-key`** 팝업에 하위 단축키 목록이 자동으로 나타납니다.

---

## 목차

1. [Part 1. IDE 사용을 위한 필수 Vim 단축키](#part-1-ide-사용을-위한-필수-vim-단축키)
   - [1.1 모드 전환과 저장/종료](#11-모드-전환과-저장종료)
   - [1.2 커서 이동 & 점프 히스토리](#12-커서-이동--점프-히스토리)
   - [1.3 Vim 편집의 핵심: 동사 + 텍스트 오브젝트](#13-vim-편집의-핵심-동사--텍스트-오브젝트)
   - [1.4 줄 단위 편집 · 비주얼 모드 · 클립보드](#14-줄-단위-편집--비주얼-모드--클립보드)
   - [1.5 파일 내 검색과 치환](#15-파일-내-검색과-치환)
   - [1.6 창(Split) · 버퍼(Buffer) · 폴딩 · 내장 터미널](#16-창split--버퍼buffer--폴딩--내장-터미널)
2. [Part 2. 설치된 IDE 플러그인별 사용 가이드](#part-2-설치된-ide-플러그인별-사용-가이드)
   - [2.1 파일 탐색기 — `neo-tree.nvim`](#21-파일-탐색기--neo-treenvim)
   - [2.2 프로젝트 검색 — `telescope.nvim` + `fzf-native`](#22-프로젝트-검색--telescopenvim--fzf-native)
   - [2.3 코드 분석 · 리팩토링 — `nvim-lspconfig` + `mason.nvim` + `goto-preview` + `tiny-code-action` + `inc-rename`](#23-코드-분석--리팩토링--nvim-lspconfig--masonnvim--goto-preview--tiny-code-action--inc-rename)
   - [2.4 자동완성 & 스니펫 — `blink.cmp` + `friendly-snippets`](#24-자동완성--스니펫--blinkcmp--friendly-snippets)
   - [2.5 포매팅 & 린팅 — `conform.nvim` + `nvim-lint`](#25-포매팅--린팅--conformnvim--nvim-lint)
   - [2.6 진단 패널 · 심볼 아웃라인 · TODO — `trouble.nvim` + `todo-comments.nvim`](#26-진단-패널--심볼-아웃라인--todo--troublenvim--todo-commentsnvim)
   - [2.7 편집 가속 · 점프 · 멀티커서 — `flash` · `vim-visual-multi` · `mini.surround` · `ts-comments` · `autopairs` · `autotag`](#27-편집-가속--점프--멀티커서--flash--vim-visual-multi--minisurround--ts-comments--autopairs--autotag)
   - [2.8 Git 통합 — `gitsigns.nvim` · `lazygit` · `diffview.nvim`](#28-git-통합--gitsignsnvim--lazygit--diffviewnvim)
   - [2.9 디버거 — `nvim-dap` + `nvim-dap-ui`](#29-디버거--nvim-dap--nvim-dap-ui)
   - [2.10 테스트 러너 — `neotest`](#210-테스트-러너--neotest)
   - [2.11 UI · 테마 · 커서 · 한영 전환 · 버퍼 탭 · 플러그인 관리](#211-ui--테마--커서--한영-전환--버퍼-탭--플러그인-관리)
   - [2.12 Markdown · AI 코딩 에이전트 연동 — `render-markdown` · `markdown-preview` · `instant-mate`](#212-markdown--ai-코딩-에이전트-연동--render-markdown--markdown-preview--instant-mate)
3. [Part 3. 언어별(TS/React/Vue · Python · Ruby · Dart) 실전 팁](#part-3-언어별tsreactvue--python--ruby--dart-실전-팁)
4. [Part 4. 상황별 빠른 레시피](#part-4-상황별-빠른-레시피)

---

## Part 1. IDE 사용을 위한 필수 Vim 단축키

### 1.1 모드 전환과 저장/종료

| 단축키 | 모드 | 동작 |
|---|---|---|
| `i` / `a` | Normal → Insert | 커서 앞 / 커서 뒤에 입력 시작 |
| `I` / `A` | Normal → Insert | 현재 줄 맨 앞(들여쓰기 뒤) / 맨 끝에 입력 |
| `o` / `O` | Normal → Insert | 아래 / 위에 새 줄 만들고 입력 |
| `v` / `V` / `<C-v>` | Normal → Visual | 문자 선택 / 줄 단위 선택 / 사각형 블록 선택 |
| `<Esc>` | 모든 모드 → Normal | Normal 모드로 복귀 (Normal에서 누르면 검색 하이라이트 해제) |
| `<C-s>` 또는 `<leader>w` | Normal/Insert | 파일 저장 |
| `<leader>ua` | Normal | **자동저장 ON/OFF 토글** (기본 활성: 포커스/버퍼 이탈 시 즉시, 수정 후 1초 뒤 자동 저장) |
| `<leader>q` / `<leader>Q` | Normal | 현재 창 닫기 / Neovim 전체 종료 |
| `:wq` / `:q!` | Command | 저장 후 닫기 / 변경 무시하고 강제 닫기 |

### 1.2 커서 이동 & 점프 히스토리

| 단축키 | 동작 |
|---|---|
| `h` `j` `k` `l` | 좌 / 하 / 상 / 우 이동 (래핑된 줄도 시각적 줄 단위로 자연 이동) |
| `w` / `b` / `e` | 다음 단어 시작 / 이전 단어 시작 / 단어 끝 |
| `0` / `^` / `$` | 줄 맨 앞 / 첫 공백 아닌 문자 / 줄 맨 끝 |
| `f<문자>` / `t<문자>` | 현재 줄에서 `<문자>`로 이동 / 직전으로 이동 (`;` 다음, `,` 이전) |
| `gg` / `G` / `:<줄번호>` | 파일 맨 위 / 맨 아래 / 특정 줄 이동 |
| `<C-d>` / `<C-u>` | 반 페이지 아래 / 위로 이동 (커서 자동 중앙 정렬) |
| `%` | 짝이 맞는 괄호 `() {} []` / 태그 간 이동 |
| `<C-o>` / `<C-i>` | **이전 점프 위치로 뒤로 가기 / 앞으로 가기** (`gd`로 정의 이동 후 복귀할 때 필수!) |
| `gi` | 마지막으로 입력(Insert)하던 위치로 돌아가 입력 재개 |
| `zz` / `zt` / `zb` | 현재 줄을 화면 중앙 / 상단 / 하단으로 스크롤 |

### 1.3 Vim 편집의 핵심: 동사 + 텍스트 오브젝트

Vim 편집은 **`[동사] + [범위(i=안쪽 / a=바깥포함)] + [대상]`** 조합을 익히면 생산성이 크게 올라갑니다.

- **동사**: `d`(삭제/잘라내기), `c`(삭제 후 즉시 입력), `y`(복사), `v`(선택), `=`(들여쓰기 정리)
- **대상**: `w`(단어), `"` `'` `` ` ``(따옴표), `(` `{` `[` `<`(괄호), `t`(HTML/JSX/Vue 태그), `p`(문단)

| 조합 예시 | 동작 |
|---|---|
| `ciw` / `diw` / `yiw` | 커서가 놓인 **단어** 변경 / 삭제 / 복사 |
| `ci"` / `da"` | 큰따옴표 **안쪽 내용** 변경 / 따옴표 포함 삭제 |
| `ci(` / `di{` / `ya[` | 괄호 안쪽 내용 변경 / 중괄호 안 삭제 / 대괄호 포함 복사 |
| `cit` / `dat` | HTML/JSX/Vue **태그 안쪽 내용** 변경 / 태그 통째로 삭제 |
| `dd` / `yy` / `cc` | 현재 줄 삭제 / 복사 / 변경 |
| `D` / `C` | 커서부터 줄 끝까지 삭제 / 변경 |
| `x` / `r<문자>` | 글자 1개 삭제 / 글자 1개 교체 |
| `.` (마침표) | **방금 수행한 편집 명령 반복** (예: `ciw` 후 다른 단어로 이동해 `.`만 누르기) |
| `u` / `<C-r>` | 실행 취소 (Undo — 파일 닫았다 열어도 유지됨) / 다시 실행 (Redo) |

### 1.4 줄 단위 편집 · 비주얼 모드 · 클립보드

이 설정은 `clipboard = "unnamedplus"`가 켜져 있어 **macOS 클립보드(`Cmd+C`/`Cmd+V`)와 자동 연동**됩니다.

| 단축키 | 모드 | 동작 |
|---|---|---|
| `p` / `P` | Normal | 커서 뒤 / 앞에 붙여넣기 |
| `<leader>p` | Visual | 선택한 영역을 덮어쓰되 **복사해 둔 레지스터를 덮어쓰지 않고 유지** |
| `J` / `K` | Visual | 선택한 줄들을 아래 / 위로 통째로 이동 (자동 들여쓰기 포함) |
| `>` / `<` | Visual | 들여쓰기 증가 / 감소 (**선택 상태가 유지**되어 연속 조절 가능) |
| `>>` / `<<` | Normal | 현재 줄 들여쓰기 증가 / 감소 |
| `q<문자>` ... `q` | Normal | 매크로 녹화 시작/종료 (`@<문자>`로 재생, `@@`로 직전 매크로 반복) |

### 1.5 파일 내 검색과 치환

| 단축키 / 명령 | 동작 |
|---|---|
| `/<검색어>` / `?<검색어>` | 아래 방향 / 위 방향 검색 (소문자만 쓰면 대소문자 무시, 대문자 포함 시 구분) |
| `n` / `N` | 다음 / 이전 검색 결과 이동 (화면 중앙 정렬) |
| `*` / `#` | 커서 아래 단어와 동일한 다음 / 이전 단어 즉시 검색 |
| `<Esc>` | 검색 하이라이트 끄기 |
| `:%s/기존/변경/gc` | 파일 전체 치환 (`c`: 하나씩 확인, 하단 분할 창에서 실시간 미리보기 지원) |
| `:'<,'>s/기존/변경/g` | Visual로 선택한 범위만 치환 (`V`로 선택 후 `:s/기존/변경/g` 입력) |

### 1.6 창(Split) · 버퍼(Buffer) · 폴딩 · 내장 터미널

| 단축키 | 동작 |
|---|---|
| `<leader>sv` / `<leader>sh` | 수직 분할(좌우) / 수평 분할(상하) |
| `<leader>se` / `<leader>sx` | 분할 창 크기 균등화 / 현재 분할 창 닫기 |
| `<leader>sz` | 현재 분할 창 **최대화 / 원래 레이아웃 복구 토글** (`Snacks.zen.zoom`) |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | 좌 / 하 / 상 / 우 창으로 포커스 이동 |
| `<M-Up/Down/Left/Right>` (`Option + 방향키`) | 현재 창 높이/너비 조절 |
| `<S-h>` / `<S-l>` | 이전 버퍼 / 다음 버퍼 전환 (상단 탭 이동) |
| `<leader>bd` / `<leader>bo` | 현재 버퍼 닫기 (창 레이아웃 유지) / 다른 버퍼 모두 닫기 |
| `za` / `zR` / `zM` | 현재 코드 블록 접기·펼치기 / 전체 펼치기 / 전체 접기 |
| `<C-/>` | 내장 터미널 토글 (Normal·Terminal 모드 모두 동작) |
| `<Esc><Esc>` | 터미널 모드에서 Normal 모드로 빠져나오기 (스크롤·복사 가능) |

> **팁**: 도움말(`help`), Quickfix, Trouble, Neotest 출력창 등 보조 창은 대부분 **`q`** 한 번으로 바로 닫을 수 있습니다.

---

## Part 2. 설치된 IDE 플러그인별 사용 가이드

### 2.1 파일 탐색기 — `neo-tree.nvim`

VS Code 스타일의 좌측 사이드바 파일 트리입니다. 현재 편집 중인 파일을 자동으로 따라가며, **전체 경로 검색**(`find_by_full_path_words`)과 **절대·상대 라인번호**(`5j`, `12G` 등으로 즉시 이동)가 활성화되어 있습니다.

| 단축키 | 위치 | 동작 |
|---|---|---|
| `<leader>e` | 전역 | 파일 탐색기 열기/닫기 (현재 파일 위치 자동 강조) |
| `<leader>E` | 전역 | 파일 탐색기로 포커스 이동 |
| `l` 또는 `<CR>` | Neo-tree 내부 | 파일 열기 / 폴더 펼치기 |
| `h` | Neo-tree 내부 | 폴더 접기 |
| `a` | Neo-tree 내부 | 새 파일 생성 (끝에 `/`를 붙이면 폴더 생성, 예: `src/utils/`) |
| `r` / `d` | Neo-tree 내부 | 이름 변경 / 삭제 |
| `c` / `m` / `p` | Neo-tree 내부 | 복사 / 이동 / 붙여넣기 |
| `s` / `S` | Neo-tree 내부 | 수직 / 수평 분할 창으로 파일 열기 |
| `P` | Neo-tree 내부 | 파일 미리보기 창 토글 |
| `/` | Neo-tree 내부 | 전체 경로 포함 실시간 검색 (공백으로 경로+파일명 조합, 예: `plugins editor`) |
| `<C-n>` / `<C-p>` | `/` 검색창 내부 | 검색창을 닫지 않고 결과 목록 아래 / 위로 이동 |
| `<S-CR>` / `<C-x>` | `/` 검색창 / 트리 | 필터 결과를 유지한 채 검색창 닫기 (`<S-CR>`) / 필터 해제 (`<C-x>`) |
| `f` | Neo-tree 내부 | 입력 후 `<CR>` 시 필터 유지 검색 (`filter_on_submit`) |
| `H` | Neo-tree 내부 | 숨김 파일 표시 토글 |
| `?` | Neo-tree 내부 | Neo-tree 전체 단축키 도움말 보기 |

---

### 2.2 프로젝트 검색 — `telescope.nvim` + `fzf-native`

`ripgrep`(`rg`)과 `fd`, `fzf-native` C 확장을 사용한 초고속 퍼지 검색기입니다.

| 단축키 | 동작 |
|---|---|
| `<leader><space>` 또는 `<leader>ff` | 프로젝트 파일명으로 검색 |
| `<leader>fg` | 프로젝트 전체 문자열 실시간 검색 (Live Grep) |
| `<leader>fw` | 커서 아래 단어로 프로젝트 전체 검색 |
| `<leader>fb` | 현재 열려 있는 버퍼 검색 |
| `<leader>fr` | 최근 열었던 파일 검색 |
| `<leader>f/` | 현재 파일 내 퍼지 검색 |
| `<leader>fs` / `<leader>fS` | 현재 파일 심볼(함수·클래스) / 워크스페이스 전체 심볼 검색 |
| `<leader>fd` | 프로젝트 전체 진단(에러·경고) 검색 |
| `<leader>fq` | Quickfix 목록 퍼지 검색 |
| `<leader>gs` | Git 변경 파일(Modified/Untracked) 검색 |
| `<leader>fk` / `<leader>fh` | 등록된 단축키 검색 / Neovim 도움말 검색 |

**Telescope 팝업 내부 조작**:
- `<C-n>` / `<C-p>` 또는 `↓` / `↑`: 항목 이동
- `<CR>`: 현재 창에 열기
- `<C-v>` / `<C-x>` / `<C-t>`: 수직 분할 / 수평 분할 / 새 탭으로 열기
- `<C-q>`: 검색 결과 전체를 **Quickfix 목록**으로 보내기 (`<leader>xq`, `:copen`, `<leader>fq`로 확인 · Quickfix 창에서 `dd` / Visual `d`로 완료 항목 삭제)

---

### 2.3 코드 분석 · 리팩토링 — `nvim-lspconfig` + `mason.nvim` + `goto-preview` + `tiny-code-action` + `inc-rename`

파일을 열면 언어별 LSP가 자동 실행됩니다. (`vtsls`, `vue_ls`, `eslint`, `tailwindcss`, `html`, `cssls`, `jsonls`, `basedpyright`, `ruff`, `ruby_lsp`, `dartls`, `lua_ls`, `marksman`)

| 단축키 | 동작 |
|---|---|
| `gd` | **정의로 이동** (Telescope — 여러 정의가 있으면 미리보기 선택) |
| `gD` | 선언으로 이동 |
| `gr` | **참조(사용처) 전체 찾기** (Telescope) |
| `gI` | 구현체로 이동 |
| `gy` | 타입 정의로 이동 |
| `K` | 커서 심볼의 타입·문서 호버 팝업 (한 번 더 `K`를 누르면 팝업 내부로 들어가 스크롤 가능) |
| `gK` | 함수 파라미터 시그니처 도움말 |
| `<leader>ca` | **코드 액션 (diff 미리보기)** (`tiny-code-action.nvim` + Telescope — 자동 import, Quick Fix, 리팩토링 변경 사항을 미리보며 적용, Visual 선택 지원) |
| `<leader>cr` | **심볼 이름 일괄 변경 (실시간 인라인 미리보기)** (`inc-rename.nvim` — 입력하면서 변경될 위치가 실시간 하이라이트됨) |
| `<leader>ci` | Inlay Hints(타입·파라미터 인라인 힌트) 토글 |
| `]]` / `[[` | 현재 파일 내 동일 심볼 참조 다음 / 이전으로 점프 (`snacks.words`) |
| `<leader>cd` | 현재 줄 에러/경고 상세 메시지 팝업 |
| `[d` / `]d` | 이전 / 다음 에러·경고로 이동 |
| `<leader>cl` | 현재 버퍼에 연결된 LSP 상태 점검 (`:checkhealth vim.lsp`) |
| `<leader>cm` | **Mason** UI 열기 (LSP·포매터·린터·디버거 설치/업데이트/확인) |

**정의·참조 플로팅 미리보기 (`goto-preview`)**:
현재 커서 위치를 유지한 채 작은 플로팅 창으로 정의·구현·타입·참조를 미리 볼 수 있습니다. (플로팅 창 안에서 중첩 미리보기도 지원)

| 단축키 | 동작 |
|---|---|
| `gpd` | **정의 미리보기** (Definition) |
| `gpD` | 선언 미리보기 (Declaration) |
| `gpi` | 구현체 미리보기 (Implementation) |
| `gpt` | 타입 정의 미리보기 (Type Definition) |
| `gpr` | 참조 미리보기 (References — Telescope) |
| `gP` | 열려 있는 미리보기 창 모두 닫기 |

**미리보기 플로팅 창 내부 조작**:
- `<CR>`: 플로팅 창을 닫고 **현재 창(전체화면)** 으로 바로 이동
- `<C-v>` / `<C-x>`: 플로팅 창을 닫고 **수직 분할(`vsplit`)** / **수평 분할(`split`)** 로 열기
- `q`: 현재 미리보기 창 닫기

---

### 2.4 자동완성 & 스니펫 — `blink.cmp` + `friendly-snippets`

입력 모드에서 LSP, 파일 경로, 스니펫, 현재 버퍼 단어를 Rust 기반 퍼지 매칭으로 초고속 제안합니다.

| 단축키 (Insert 모드) | 동작 |
|---|---|
| `<Tab>` 또는 `<C-y>` | 선택된 자동완성 항목 확정 (함수면 괄호 자동 추가) / 스니펫 다음 입력 칸으로 점프 (`<Tab>`) |
| `<S-Tab>` | 스니펫 이전 입력 칸으로 점프 |
| `<C-n>` / `<C-p>` 또는 `↓` / `↑` | 다음 / 이전 자동완성 후보 선택 |
| `<CR>` | 항상 일반 줄바꿈 (자동완성을 확정하지 않음) |
| `<C-space>` | 자동완성 메뉴 수동 열기 / 문서 팝업 토글 |
| `<C-e>` | 자동완성 취소 및 메뉴 닫기 |
| `<C-b>` / `<C-f>` | 자동완성 문서 팝업 위 / 아래 스크롤 |

---

### 2.5 포매팅 & 린팅 — `conform.nvim` + `nvim-lint`

- **저장 시 자동 포매팅**이 기본 활성화되어 있습니다:
  - TS / JS / JSX / TSX / Vue → `eslint` LSP (`LspEslintFixAll` 자동 적용; Prettier는 자동 적용 비활성화 · `<leader>cf`로 수동 실행 가능)
  - HTML / CSS / JSON / YAML / Markdown → 자동 적용 비활성화 (`<leader>cf`로 Prettier 수동 실행 가능)
  - Python → `ruff_organize_imports` + `ruff_format`
  - Ruby → `rubocop`
  - Dart → `dart_format` (`dart format`)
  - Lua → `stylua`
- **린팅**: TS/JS/Vue는 `eslint` LSP, Python은 `ruff` LSP, Ruby는 `nvim-lint`(`rubocop`), Dart는 `dartls` LSP(Dart Analyzer)가 백그라운드에서 자동 진단합니다.

| 단축키 / 명령 | 동작 |
|---|---|
| `<leader>cf` | 현재 파일(또는 Visual 선택 영역) 수동 포매팅 |
| `<leader>uf` | **저장 시 자동 포매팅 ON/OFF 토글** (포맷 규칙이 다른 레거시 파일 수정 시 유용) |
| `:ConformInfo` | 현재 버퍼에 연결된 포매터 및 실행 경로 확인 |

---

### 2.6 진단 패널 · 심볼 아웃라인 · TODO — `trouble.nvim` + `todo-comments.nvim`

하단/우측에 IDE 스타일의 구조화된 목록 패널을 띄웁니다.

| 단축키 | 동작 |
|---|---|
| `<leader>xx` | **프로젝트 전체 에러/경고 패널** 토글 |
| `<leader>xX` | **현재 파일 에러/경고 패널** 토글 |
| `<leader>cs` | **현재 파일 심볼 아웃라인** (함수/클래스/메서드 트리) 토글 — 아웃라인 창 안에서 **`a`**로 상수·변수 포함 전체 심볼 토글 |
| `<leader>cI` / `<leader>cO` | **Call Hierarchy** — 현재 함수를 호출하는 곳(Incoming) / 현재 함수가 호출하는 곳(Outgoing) 트리 토글 |
| `<leader>xq` | Quickfix 목록 패널 토글 |
| `<leader>xt` / `<leader>ft` | `TODO` / `FIXME` / `HACK` / `NOTE` 주석 목록 (Trouble / Telescope) |
| `]t` / `[t` | 다음 / 이전 TODO 주석으로 점프 |

> **Quickfix 정리**: 기본 Quickfix/Location 창(`:copen` 등)에서 `dd`(Normal) 또는 `d`(Visual 선택)로 확인이 끝난 항목을 목록에서 바로 삭제할 수 있습니다.

---

### 2.7 편집 가속 · 점프 · 멀티커서 — `flash` · `vim-visual-multi` · `mini.surround` · `ts-comments` · `autopairs` · `autotag`

#### 1) 화면 내 즉시 점프 (`flash.nvim`)
AceJump / EasyMotion 스타일로 화면 어디든 2~3타 만에 이동하거나 구문을 선택합니다.

| 단축키 | 모드 | 동작 |
|---|---|---|
| `s` | Normal / Visual / Operator | 글자 입력 후 화면에 뜨는 라벨 키를 눌러 **즉시 점프** |
| `S` | Normal / Visual / Operator | **Treesitter 구문 단위**(함수·블록 등)로 라벨 선택 |
| `r` | Operator (`yr`, `dr` 등) | 멀리 있는 위치에 복사·삭제 등을 수행한 뒤 원래 커서로 복귀 |
| `R` | Visual / Operator | 검색어와 Treesitter 구문을 조합해 범위 선택 |
| `<C-s>` | `/` 검색 중 (Cmdline) | 일반 `/` 검색 도중 Flash 라벨 표시 토글 |

#### 2) 멀티커서 편집 (`vim-visual-multi`)
VS Code의 `Cmd+D`처럼 같은 단어를 하나씩 추가 선택해 한 번에 수정합니다.

| 단축키 | 동작 |
|---|---|
| `<C-n>` | 커서 아래 단어 선택 → 누를 때마다 다음 같은 단어를 하나씩 추가 선택 |
| `q` / `Q` | 현재 항목 건너뛰고 다음 선택 / 현재 커서 선택 해제 |
| `c` / `i` / `a` | 선택된 모든 위치 한 번에 수정 |
| `<Esc>` | 멀티커서 모드 종료 |

#### 3) 주석 · 감싸기 · 자동 닫기

| 플러그인 | 단축키 / 동작 | 예시 |
|---|---|---|
| **주석 (`ts-comments` + 내장 `gc`)** | `gcc` (현재 줄 토글), `gc` + 모션/Visual | `gcip`(문단 주석), JSX `{/* ... */}`·Vue `<!-- ... -->` 자동 인식 |
| **감싸기 (`mini.surround`)** | `gsa`(추가), `gsd`(삭제), `gsr`(교체) | `gsaiw"` → 단어를 `"`로 감싸기<br>`gsd"` → 양쪽 `"` 제거<br>`gsr"'` → `"`를 `'`로 교체 |
| **괄호 자동 닫기 (`nvim-autopairs`)** | 자동 동작 | `(`, `{`, `[`, `"`, `'` 입력 시 짝 자동 완성 |
| **태그 자동 닫기/리네임 (`nvim-ts-autotag`)** | 자동 동작 (HTML/JSX/TSX/Vue/ERB) | `<div>` 입력 시 `</div>` 자동 생성, 여는 태그 수정 시 닫는 태그 동시 수정 |

---

### 2.8 Git 통합 — `gitsigns.nvim` · `lazygit` · `diffview.nvim`

#### 1) 줄 단위 변경 표시 & Hunk 관리 (`gitsigns.nvim`)
| 단축키 | 동작 |
|---|---|
| `]h` / `[h` | 다음 / 이전 Git 변경 구간(Hunk)으로 이동 |
| `<leader>ghp` | 현재 Hunk 변경 내용 인라인 미리보기 |
| `<leader>ghs` / `<leader>ghr` | 현재 Hunk(또는 Visual 선택 줄) **스테이징 / 되돌리기(Reset)** |
| `<leader>ghS` / `<leader>ghR` | 현재 파일 전체 스테이징 / 되돌리기 |
| `<leader>gb` | 현재 줄의 상세 `git blame` 팝업 (커밋 메시지 포함) |
| `<leader>gB` | 줄 끝 인라인 Blame 표시 토글 |
| `ih` (Visual/Operator) | 현재 Hunk를 텍스트 오브젝트로 선택 (예: `dih`, `vih`) |

#### 2) 전체 Git 워크플로우 (`lazygit`) & 정밀 Diff (`diffview.nvim`)
| 단축키 | 동작 |
|---|---|
| `<leader>gs` | Git 변경 파일 목록 검색·미리보기 (Telescope `git_status`) |
| `<leader>gg` | **Lazygit** 플로팅 창 열기 (스테이징, 커밋, 브랜치, 리베이스, 푸시 모두 TUI로 처리) |
| `<leader>gl` | Lazygit 커밋 로그 바로 열기 |
| `<leader>gd` / `<leader>gD` | **Diffview** 나란히 비교 화면 열기 / 닫기 (PR 리뷰·충돌 해결에 최적) |
| `<leader>gH` | 현재 파일의 Git 변경 히스토리 탐색 |
| `<leader>gL` | 저장소 전체 커밋 히스토리 탐색 |

---

### 2.9 디버거 — `nvim-dap` + `nvim-dap-ui`

VS Code와 같은 브레이크포인트·스텝 실행·변수 감시·인라인 값 표시(`nvim-dap-virtual-text`)를 지원합니다. 디버그를 시작하면 DAP UI가 자동으로 열리고 종료 시 자동으로 닫힙니다.

| 단축키 | 대체 키 | 동작 |
|---|---|---|
| `<leader>db` | — | 브레이크포인트 토글 |
| `<leader>dB` | — | **조건부 브레이크포인트** 설정 (예: `i > 10`) |
| `<leader>dc` | `<F5>` | 디버그 시작 / 다음 브레이크포인트까지 계속 |
| `<leader>do` | `<F10>` | Step Over (다음 줄) |
| `<leader>di` | `<F11>` | Step Into (함수 안으로) |
| `<leader>dO` | `<F12>` | Step Out (함수 밖으로) |
| `<leader>de` | — | 커서 아래 변수/선택 표현식 즉시 평가 (Normal/Visual) |
| `<leader>dr` | — | 디버그 REPL 콘솔 토글 |
| `<leader>dl` | — | 직전 디버그 세션 다시 실행 |
| `<leader>du` | — | DAP UI 수동 토글 |
| `<leader>dt` | — | 디버그 세션 종료 |

---

### 2.10 테스트 러너 — `neotest`

에디터 안에서 바로 테스트를 실행하고 통과/실패 아이콘과 실패 원인을 인라인으로 확인합니다.  
지원 러너: **Vitest**, **Jest**, **Pytest**, **RSpec**, **Minitest**, **Dart (`dart test`)**

| 단축키 | 동작 |
|---|---|
| `<leader>tn` | 커서에서 **가장 가까운 테스트 1개** 실행 |
| `<leader>tf` | **현재 파일의 모든 테스트** 실행 |
| `<leader>ta` | **프로젝트 전체 테스트** 실행 |
| `<leader>tl` | 직전에 실행했던 테스트 다시 실행 |
| `<leader>td` | 커서에서 가장 가까운 테스트를 **디버거(DAP)로 실행** (브레이크포인트 정지!) |
| `<leader>ts` | 우측 **테스트 트리 요약 패널** 토글 |
| `<leader>to` | 실패/통과 상세 출력 팝업 보기 |
| `<leader>tO` | 하단 출력 패널 토글 |
| `<leader>tS` | 실행 중인 테스트 중단 |

---

### 2.11 UI · 테마 · 커서 · 한영 전환 · 버퍼 탭 · 플러그인 관리

| 단축키 / 기능 | 동작 |
|---|---|
| `<leader>ub` | **라이트/다크 테마 수동 전환** (기본적으로 macOS 시스템 라이트/다크 모드를 자동 감지해 `Catppuccin Latte` ↔ `Mocha`로 실시간 전환됩니다) |
| `<leader>ua` | **자동저장 ON/OFF 토글** (포커스/버퍼 이탈 시 즉시 저장, Insert/수정 후 1초 지연 저장) |
| `<leader>bp` / `<leader>bP` | 현재 버퍼 탭 고정(Pin) / 고정되지 않은 버퍼 모두 닫기 |
| `<leader>bl` / `<leader>bh` | 현재 버퍼 기준 오른쪽 / 왼쪽 버퍼 모두 닫기 |
| `<leader>un` / `<leader>uN` | 알림(Notification) 히스토리 보기 / 현재 알림 닫기 |
| `<leader>l` | **Lazy.nvim** 플러그인 관리자 열기 (로딩 속도 프로파일링, 상태 확인) |
| `<leader>;` / `[;` / `];` | **상단 Breadcrumbs (`dropbar.nvim`)** — winbar 심볼 인터랙티브 피커 / 현재 컨텍스트 시작점 이동 / 다음 컨텍스트 선택 |
| **커서 잔상 (`smear-cursor.nvim`)** | 자동 동작 — `flash.nvim` 점프나 창 전환 시 커서 이동 궤적을 부드럽게 표시해 위치 가시성 향상 |
| **자동 영문 전환 (`im-select.nvim`)** | 자동 동작 — macOS에서 Insert/Cmdline 모드를 벗어나거나 창 포커스를 되찾으면 입력기를 영문(`ABC`)으로 자동 전환 (`im-select` 또는 `macism` 필요) |

---

### 2.12 Markdown · AI 코딩 에이전트 연동 — `render-markdown` · `markdown-preview` · `instant-mate`

| 단축키 | 모드 | 동작 |
|---|---|---|
| `<leader>um` | Normal | Markdown 인버퍼 렌더링 토글 (`render-markdown.nvim` — 제목, 표, 체크박스, 코드블록 시각화) |
| `<leader>cp` | Normal (`markdown`) | 브라우저에서 Markdown 실시간 프리뷰 열기/닫기 (`markdown-preview.nvim`) |
| `<leader>im` | Normal / Visual | **InstantMate** 읽기 전용 AI Q&A 사이드 패널 열기 / 포커스 / 선택 영역 첨부 (`instant-mate.nvim`) |
| `<leader>iM` | Normal / Visual | InstantMate 에이전트 선택 |
| `<leader>iq` | Normal | InstantMate 세션 닫기 |
| `gf` / `gF` / `<CR>` | InstantMate 응답창 | 답변 내 `파일:라인`·마크다운 파일 링크를 좌측 에디터 창에서 바로 열기 |
| `gy` / `gm` | InstantMate 패널 | 커서 위치 코드 블록 클립보드 복사(`gy`) / 통합 Agent·Model·Effort 선택 팝업(`gm`) |
| `go` / `:InstantMatePreview` | InstantMate 패널 / 명령어 | 질문·응답 전문(마크다운 · Mermaid 차트) 브라우저 미리보기 열기 |
| `:InstantMateToggleNumber` | 명령어 | InstantMate 응답창 줄번호 표시 토글 *(기본 표시)* |
| `<leader>ay` | Normal / Visual | 외부 코딩 에이전트용 `@상대경로:줄번호` (Visual 모드: `@상대경로:시작-끝`) 클립보드 복사 |

---

## Part 3. 언어별(TS/React/Vue · Python · Ruby · Dart) 실전 팁

### TypeScript / JavaScript / React / Vue
- **의존성 추적**: React(`.tsx`/`.jsx`)와 Vue(`.vue`) 컴포넌트 태그나 `import` 위에서 `gd`를 누르면 해당 컴포넌트 파일로 바로 이동하고, `<C-o>`로 원래 파일로 복귀합니다.
- **Vue 하이브리드 모드**: `vue_ls`(HTML/CSS) + `vtsls` + `@vue/typescript-plugin`(TS/Props)이 함께 동작하므로 `<template>` 안의 변수·컴포넌트에서도 `K`, `gd`, `gr`, `<leader>cr`이 동작합니다.
- **Tailwind CSS**: 클래스명 입력 시 자동완성과 hover 시 실제 CSS 변환 결과가 표시됩니다.
- **자동 Import**: 미선언 심볼 위에서 `<leader>ca` → `Add import from ...` 선택.

### Python
- **가상환경(`venv`) 인식**: 프로젝트 가상환경을 활성화(`source .venv/bin/activate`)한 터미널에서 `nvim`을 실행하면 `basedpyright`, `pytest`, `debugpy`가 해당 환경 패키지를 자동 인식합니다.
- **린트·포매팅**: 저장 시 `ruff`가 import 정렬(`ruff_organize_imports`)과 포매팅(`ruff_format`)을 동시에 처리합니다.
- **테스트 디버깅**: 테스트 함수 안에 `<leader>db`로 브레이크포인트를 찍고 `<leader>td`를 누르면 `pytest`가 DAP 디버거로 즉시 실행됩니다.

### Ruby
- **프로젝트 버전 우선 (`PATH = "append"`)**: Mason 도구가 PATH 뒤에 붙기 때문에, 프로젝트에 `rbenv`/`mise` + `Gemfile`로 설치된 `ruby-lsp`, `rubocop`이 있으면 프로젝트 버전을 우선 사용합니다.
- **디버깅 준비**: Ruby 디버거(`rdbg`)를 쓰려면 `gem install debug` 또는 `Gemfile`에 `gem "debug"`가 포함되어 있어야 합니다.
- **테스트**: RSpec(`*_spec.rb`)과 Minitest(`*_test.rb`) 모두 `<leader>tn` / `<leader>tf`로 바로 실행됩니다.

### Dart
- **SDK 내장 툴체인**: `PATH`에 `dart`가 있으면 `dartls`(LSP/진단/자동 import), `dart_format`(저장 시 자동 포매팅), `dart debug_adapter`(DAP 디버깅), `dart test`(`neotest-dart`)가 별도 Mason 설치 없이 바로 동작합니다.
- **디버깅**: `<leader>db`로 브레이크포인트를 찍고 `<leader>dc`(`<F5>`)를 누르면 현재 파일 또는 `bin/main.dart`를 실행해 디버깅할 수 있습니다.
- **테스트**: `test/*_test.dart` 파일에서 `<leader>tn` / `<leader>tf`로 테스트를 실행하고 `<leader>td`로 브레이크포인트 디버깅을 시작할 수 있습니다 (`dartls` outline 연동 활성화).

---

## Part 4. 상황별 빠른 레시피

| 하고 싶은 작업 | 추천 단축키 흐름 |
|---|---|
| 프로젝트에서 특정 코드 찾아 수정하기 | `<leader>fg` → 검색어 입력 → `<CR>` → 편집 → `<C-s>` |
| 함수 정의 확인 후 원래 자리로 돌아오기 | 함수명 위에서 `gd` → 확인 후 `<C-o>` |
| 현재 위치를 유지하며 정의 미리보기 / 분할로 열기 | 함수명 위에서 `gpd` → 확인 후 `q` (또는 `<CR>` / `<C-v>` / `<C-x>`로 바로 이동) |
| 변수/컴포넌트 이름을 프로젝트 전체에서 안전하게 변경 | 심볼 위에서 `<leader>cr` → 새 이름 입력 → `<CR>` |
| 에러가 난 곳들만 빠르게 순회하며 고치기 | `<leader>xx` (전체 목록) 또는 `]d` → `<leader>ca` (자동 수정) |
| 파일 일부 변경분만 골라서 커밋하기 | `]h` → `<leader>ghp`(확인) → `<leader>ghs`(스테이징) → `<leader>gg`(Lazygit 커밋) |
| Git 변경 파일만 빠르게 찾아 열기 | `<leader>gs` → 파일 선택 → `<CR>` |
| 검색 결과·변경 파일을 체크리스트처럼 순회하며 정리하기 | `<leader>fg` / `<leader>gs` → `<C-q>`(Quickfix 전송) → `:copen`에서 확인 후 `dd`(Visual `d`)로 제거 (또는 `<leader>fq`로 재검색) |
| 실패한 단위 테스트에 브레이크포인트 걸고 원인 추적 | 실패 의심 줄에서 `<leader>db` → 테스트 함수로 이동 → `<leader>td` |
| 화면 안의 원하는 위치로 바로 점프하기 | `s` → 찾을 글자 입력 → 표시된 라벨 키 입력 (`flash.nvim`) |
| 같은 단어를 여러 개 골라 한 번에 수정하기 | 단어 위에서 `<C-n>` 반복(`q`로 건너뛰기) → `c`로 수정 → `<Esc>` (`vim-visual-multi`) |
| 특정 파일만 자동 포매팅/자동저장 끄고 작업하기 | `<leader>uf`(포매팅 토글) 또는 `<leader>ua`(자동저장 토글) |
| 단축키가 기억나지 않을 때 | `<Space>` 누르고 대기 (`which-key`) 또는 `<leader>fk` (Telescope 단축키 검색) |
