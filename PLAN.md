# Neovim Configuration Review & Plan

Rewritten 2026-09-14 after a full review of the config on Neovim 0.12.0 (WSL2, tmux).
Every file was read, and the claims below were checked with headless runs (startup messages,
`:checkhealth`, `--startuptime`, LSP attach on `.py`/`.lua`/`.ts`, treesitter state per filetype,
keymap dumps, `stylua --check`, `git ls-files --eol`).

The previous plan (2026-06-11) is folded in: items that are done or no longer true are listed
in §0, everything still open is re-stated with fresh evidence in §2–§7.

---

## 0. Status of the previous plan

Resolved since 2026-06-11:

- ✅ **All §1 bugs** (conform names, `virtual_line` typo, `:Diff`/`:DiffMain`, obsidian nil path,
  undodir mkdir, `<F2>`/`<F3>`) — verified still in place and working.
- ✅ **Quit hang without a file argument** — no longer reproduces: `nvim --headless +qa!` exits in
  80 ms. The codeium removal on 2026-08-03 was the fix. Nothing to bisect.
- ✅ **`vim._core.ui2` is "private / undocumented"** — no longer true: `:help ui2` in 0.12
  documents exactly this `require('vim._core.ui2').enable {...}` call. It is still flagged
  *experimental* upstream, so the `pcall` wrapper suggestion stands (§3), but this is no
  longer a "may break silently" risk.
- ✅ **Deno/TypeScript root logic** — turns out nvim-lspconfig's shipped `lsp/ts_ls.lua` already
  excludes deno roots (checked in the installed plugin, lines 73–78). The commented block in
  `lsp/ts_ls.lua` is a copy of it. Nothing to implement — just delete (§4).
- ✅ **Incremental selection** — Neovim 0.12 ships it natively: `an` / `in` (parent / child
  node) and `]n` / `[n` (next / previous sibling) in visual and operator-pending mode. No plugin
  needed; remove the wish and the commented `incremental_selection` block.

Still open: everything else from the old §2–§6. It is re-listed below, merged with the new findings.

---

## 1. Overall assessment

The config is in decent shape: startup is fast (94 ms total, 56 ms in `init.lua`), no startup
errors or deprecation warnings, LSP attaches correctly for Python (basedpyright + ruff), Lua and
TypeScript, and the recent additions (`:Diff`, `:Cheatsheet`, options module) are clean.

Three things deserve attention **before** any cosmetic cleanup:

1. **Treesitter highlighting is silently off for most languages** (§2.1). This is a regression
   from the 0.12 / main-branch migration and the single most impactful finding.
2. **22 Lua files have CRLF line endings** (§2.2). `stylua --check` fails on all of them, and it
   will bite the moment anything diffs or greps these files.
3. **Indent options are inconsistent** (§2.3): `tabstop=4` but `shiftwidth` is still the default
   8 and `expandtab` is off, so `>>` in a new buffer inserts two tabs.

After those, the biggest lever is the dead-code sweep (§4): roughly 700 of the 2 800 config lines
are commented-out alternatives or kickstart tutorial prose.

---

## 2. Bugs (fix first)

- [x] **2.1 Treesitter highlighting only works for the file passed on the command line, plus
  lua/markdown/help/query.** — ✅ fixed 2026-09-14: `FileType` autocmd in `tree-sitter.lua`
  (highlight + treesitter `indentexpr`; folds left commented as opt-in), obsolete master-branch
  block removed from that file, and `typescript`/`tsx`/`javascript`/`json`/`yaml`/`toml` added to
  the parser list in `init.lua` (there was no JS/TS parser at all, so ts_ls buffers had no
  treesitter). Verified headlessly: py/go/rs/sh/lua/ts/json/yaml opened after startup all report
  `highlighter.active` and the treesitter indentexpr; a filetype without a parser falls through
  silently. *Original finding kept below for reference.*
  Evidence: opening `t.py`, `t.go`, `t.rs`, `t.sh` after startup gives
  `vim.treesitter.highlighter.active[buf] == nil` and legacy `syntax=python` etc. Only
  `t.lua` is treesitter-highlighted (the runtime `ftplugin/lua.lua` calls
  `vim.treesitter.start()`; so do help, query and markdown).
  The reason the *first* file looks right: `snacks.quickfile` calls `vim.treesitter.start()` on
  the startup file (traced with a hook on `vim.treesitter.start`). Every file opened afterwards
  via telescope, oil, `:e`, `gd`… falls back to regex syntax.
  On the nvim-treesitter `main` branch nothing enables highlighting for you; this was done by the
  old `highlight = { enable = true }` module that no longer exists.
  Fix — add once (e.g. in `tree-sitter.lua`'s `config`, or a new `lua/custom/treesitter.lua`):
  ```lua
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
    callback = function(ev)
      -- only start if a parser exists for this filetype; silently skip otherwise
      if not pcall(vim.treesitter.start, ev.buf) then return end
      -- optional: treesitter-based indentation (indentexpr is legacy vim for every language today)
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      -- optional: treesitter folds
      -- vim.wo.foldmethod, vim.wo.foldexpr = 'expr', 'v:lua.vim.treesitter.foldexpr()'
    end,
  })
  ```
  Verify with `:lua =vim.treesitter.highlighter.active[0] ~= nil` on a `.py` opened via telescope,
  or `:Inspect` on a keyword (should show `@keyword.python`, not `pythonStatement`).

- [x] **2.2 CRLF line endings** — ✅ fixed 2026-09-14. It was 29 tracked files, not 22 (also
  `README.md`, `doc/usage.md`, `test_kulala.http`, the issue template, and the kickstart notes).
  Done: all 29 converted to LF (content now byte-identical to the index, so no diff for them);
  new `.gitattributes` (`* text=auto eol=lf`) so every clone — Arch, WSL, or a Windows git with
  `autocrlf=true` — checks out LF; new `.editorconfig` (`end_of_line = lf`, plus 2-space indent
  for `*.lua` matching `.stylua.toml`), which Neovim 0.12 applies natively: verified that a CRLF
  file inside the repo is loaded with `fileformat=unix` and rewritten as LF on `:w`. `stylua .`
  applied once (only real drift: a trailing blank line in `keymaps.lua`); `stylua --check .` is
  clean. Both new files are untracked until you commit them.
  Side note found while testing: `v:errmsg` shows `E31: No such mapping` after opening a
  markdown file. It comes from the runtime `ftplugin/markdown.lua` `b:undo_ftplugin`
  (`sil! nunmap`), triggered when the filetype is re-applied by a lazy-loaded markdown plugin.
  Harmless, not from this config. *Original finding kept below for reference.*
  **Original:** CRLF line endings in 22 Lua files (`init.lua`, `options.lua`, `keymaps.lua`,
  `macros.lua`, `extra_plugins_settings.lua`, 14 plugin specs, `lsp/lua_ls.lua`,
  `lsp/rust_analyser.lua`). The git index has LF for all of them (`core.autocrlf=input`), so
  this is working-tree only — probably a Windows-side editor or a checkout via the Windows path.
  Consequences: `stylua --check .` reports a full-file diff on each; `git diff` will show
  whole-file changes as soon as one is touched with a LF-preserving editor.
  Fix:
  ```sh
  git ls-files '*.lua' | xargs sed -i 's/\r$//'     # normalise the working tree
  printf '* text=auto eol=lf\n' > .gitattributes    # make it stick
  ```
  and add an `.editorconfig` (`[*] end_of_line = lf`) — Neovim 0.12 honours it natively.
  Then `stylua .` once, since a few files also have genuine formatting drift.

- [x] **2.3 `shiftwidth`/`expandtab` never set** — ✅ fixed 2026-09-14: `options.lua` now sets
  `tabstop = 4`, `shiftwidth = 4`, `softtabstop = 4`, `expandtab = true` (choice: 4 spaces
  everywhere, Python-first; no Go exception — gofmt re-tabs on save, and Neovim's own Go ftplugin
  already sets `noexpandtab` in Go buffers anyway). Verified headlessly: empty buffer and new
  `.py` report 4/4/4/spaces, `>>` and `<Tab>` produce 4 spaces, and this repo's Lua files still
  get 2 spaces from `.editorconfig`. *Original finding kept below for reference.*
  **Original:** (`options.lua:73`). A fresh buffer reports
  `sw=8 ts=4 et=false`. `guess-indent` fixes it for files that already have content, but for new
  files `>>` / `o` auto-indent insert 8-column tabs. Set explicitly:
  `vim.o.shiftwidth = 4`, `vim.o.expandtab = true` (or `shiftwidth = 0` to follow `tabstop`),
  and keep `tabstop = 4`. Lua gets 2 from `.stylua.toml` only at format time, so consider a
  `FileType lua` override or an `.editorconfig` per project.

- [x] **2.4 global `conceallevel`** — ✅ fixed 2026-09-14: the top-level line is gone from
  `obsidian.lua`; `after/ftplugin/markdown.lua` sets `vim.wo[0][0].conceallevel = 2` for markdown
  windows only. At the same time (user request) render-markdown.nvim is now **enabled by default**
  for every markdown buffer, with obsidian's own UI turned off (`ui = { enable = false }`) so the
  markup is not rendered twice; render-markdown keeps `conceallevel` at 2 when not rendering
  (insert mode) and 3 while rendering. `cheatsheet.lua` sets the filetype after the float is
  open so ftplugin + rendering apply to the float, and its manual `buf_enable` block is gone.
  Verified headlessly: lua/python windows report 0, global is 0, markdown window is rendered
  (extmarks present, level 3), obsidian loads without its conceallevel warning, the cheatsheet
  float is rendered and the window behind it stays at 0. *Original finding kept below.*
  **Original:** `obsidian.lua:1` sets `vim.opt.conceallevel = 2` globally, at spec-import time,
  for every buffer and even when obsidian is disabled. Verified: `conceallevel=2` in `.lua` and
  `.ts` windows. Concealing affects JSON, LaTeX, help, and anything with a `conceal` syntax rule.
  Move it into a `FileType markdown` autocmd (or obsidian's own `ui` options) and delete the
  top-level line.

- [x] **2.5 Formatters configured but not installed** — ✅ done 2026-09-15, reframed: the binaries
  are *meant* to come from the project environment (`uv run nvim .` puts the venv bin on `$PATH`;
  conform resolves prettier/prettierd from the project's `node_modules/.bin` on its own), so
  "missing" on this machine is expected and nothing is installed globally by the config.
  Changes in `conform.lua`: `isort` → `ruff_organize_imports` (`ruff check --fix --select=I001`,
  isort-compatible, honours the project's `[tool.ruff.lint.isort]`; verified it sorts); a
  `check_formatters()` hook runs before every format-on-save and `<leader>f` and raises an
  **ERROR** notification, once per session, naming each configured formatter that is not found
  (conform itself never reports a missing entry of a `formatters_by_ft` list; it only reported
  when *all* were missing, that duplicate warning is now off); `notify_on_error = true` for
  formatters that ran and failed. `stop_after_first` lists (prettierd/prettier) only complain when
  none of the alternatives is available. Verified: Python saves clean with no toast, Go raises one
  error for goimports and none on the second save, TypeScript without prettier raises one error,
  unconfigured filetypes (markdown, json) stay silent. `goimports` install is left to the user.
  *Original finding kept below.*
  **Original:** conform silently skips them
  (`notify_on_error = false`): `isort`, `prettierd`, `prettier`, `goimports` are all missing from
  `$PATH`. Consequences: Python only gets `ruff_format` (fine, but then drop `isort` and enable
  ruff's `I` rules or use `ruff_organize_imports`); TypeScript **format-on-save does nothing**;
  Go only gets `gofmt`. Decide per language, install what you keep, and run `:ConformInfo` in a
  buffer of each type to confirm.

- [x] **2.6 `kuala.lua` dead `keys` triggers** — ✅ fixed 2026-09-15, option "let kulala own its
  mappings": `global_keymaps = true` with prefix `<leader>R`, the `keys` table and the manual
  `FileType http` autocmd in `keymaps.lua` are gone, `<leader>R` which-key group added,
  `doc/cheatsheet.md` and `doc/keymaps.md` updated with the real list. Verified: after the first
  `.http` buffer, 5 global keys (`Rs` send, `Ra` all, `Rr` replay, `Rb` scratchpad, `Ro` open) and
  15 buffer-local ones in `.http` buffers; before that, none (the plugin stays lazy on `ft`).
  Not done here: renaming the file to `kulala.lua` (§5). *Original finding kept below.*
  **Original:** `keys` for `<leader>Ra` / `<leader>Rb` are dead triggers. With
  `global_keymaps = false` kulala defines no mappings, so these `keys` entries only lazy-load the
  plugin and then do nothing. Only `<leader>Rs` works, via the manual `FileType http` autocmd in
  `keymaps.lua:134`. Pick one mechanism: either `global_keymaps = true` + `global_keymaps_prefix`
  (and delete the autocmd), or keep the autocmd and delete the `keys` table.

- [x] **2.7 `<leader>q` vs `<M-j>`/`<M-k>`** — ✅ fixed 2026-09-15, option one: `<leader>q` now
  calls `vim.diagnostic.setqflist` (diagnostics of all open buffers into the global quickfix list),
  so `<M-j>` / `<M-k>` walk diagnostics, telescope results and grep alike. `gl` kept (user habit);
  the built-ins `]d` / `[d` / `]D` / `[D` are documented in the cheatsheet. Verified: a buffer with
  4 diagnostics → `<leader>q` → 4 quickfix entries, empty location list, `<M-j>` jumps to entry 2.
  *Original finding kept below.*
  **Original:** `<leader>q` fills the **location** list
  (`vim.diagnostic.setloclist`) but the navigation keys run `:cnext`/`:cprevious` on the
  **quickfix** list, so they don't navigate diagnostics. Use `vim.diagnostic.setqflist`, or rely on
  the built-in `]d` / `[d` / `<C-w>d` (0.10+) and drop `<leader>q` and the custom `gl`.

---

## 3. Fragile / risky

- [ ] **3.1 `macros.lua` clobbers registers `q`, `d`, `a`, `c` on every start** (`q` is the
  literal example `ihello here!`, `d` is self-described as useless). Anything you record into those
  registers is lost on restart. Keep only `a` (markdown action block) and `c` (JS console.log),
  or convert them to `<leader>` mappings / LuaSnip snippets.
- [ ] **3.2 `macros.lua:49` `insert_with_register`** does `"vy` (overwrites register `v`), then
  `feedkeys` into the snacks terminal with mode `'n'`. It works by accident of timing; prefer
  `Snacks.terminal.get()` + `vim.api.nvim_chan_send(term.buf, text)` with the selection read via
  `vim.fn.getregion`.
- [ ] **3.3 `extra_plugins_settings.lua` wraps nothing in `pcall`**: `require('vim._core.ui2')`
  is documented but experimental (see §0), and `require('catppuccin.palettes')` assumes the theme
  loaded. One `pcall` around each keeps startup alive if either changes.
- [ ] **3.4 `MiniTabline*` highlights** (`extra_plugins_settings.lua:5-14`) are set once and lost
  on any `:colorscheme` reload. Move them into catppuccin's `custom_highlights = function(c) … end`
  option, which re-applies them automatically (and lets you delete the palette require).
- [ ] **3.5 `require('flash').toggle()`** (`extra_plugins_settings.lua:1`) forces flash to load at
  startup, defeating `event = 'VeryLazy'`. Same for `keymaps.lua:49` `require 'telescope.builtin'`
  (forces telescope at startup; the `<leader>bl` map can call it lazily inside a function). Use
  flash's `opts.modes.search.enabled = true` instead of toggling.
- [ ] **3.6 `s` prefix overlap**: flash maps `s` (n/x/o) while mini.surround owns `sa`, `sd`,
  `sr`, `sf`, `sh`… Neovim waits `timeoutlen` (300 ms) after `s` before jumping, and a slow `sa`
  fires flash instead of surround. Either move flash to another key (`<leader>j`? the `[J]ump`
  which-key group is already reserved and empty) or set mini.surround `mappings.prefix`.
- [ ] **3.7 `deno_and_typescript.lua`** is not required and uses the removed lspconfig framework
  API (`require 'lspconfig'`, `tsserver`). Delete. If deno projects matter, enable the shipped
  `denols` config instead: `vim.lsp.enable 'denols'` (nvim-lspconfig provides `lsp/denols.lua`
  and its `ts_ls` already yields to deno roots).
- [ ] **3.8 Environment (not config, but it affects daily use)** — from `:checkhealth`:
  tmux `escape-time` is 500 ms (>300 ms: laggy `<Esc>`/`jk`, and `<M-j>`/`<M-k>` may be mis-read
  as `<Esc>j`) and `focus-events` is off, so `FocusGained` never fires and `auto_reload_buffer.lua`
  only refreshes on `BufEnter`/`CursorHold`. Add to `~/.tmux.conf`:
  `set-option -sg escape-time 10` and `set-option -g focus-events on`.
  Also: Neovim 0.12.5 is available (running 0.12.0).

---

## 4. Dead code & cleanup (one mechanical pass)

Numbers are approximate lines that can go.

- [ ] **`init.lua`** (~150): kickstart ASCII banner + tutorial (lines 1–85), the commented
  `kickstart.plugins.*` requires, and the second `vim.cmd.colorscheme 'catppuccin'` (already done
  in `catppuccin.lua`). Then delete `lua/kickstart/plugins/` entirely (debug, indent_line, lint,
  gitsigns, neo-tree are never imported); keep `lua/kickstart/health.lua` if you still run
  `:checkhealth kickstart`, otherwise delete it too.
- [ ] **`snacks.lua`** (270 of 398 lines are comments): the whole commented `keys` block and
  toggle list is the upstream README example. Keep the live config only.
- [ ] **`tree-sitter.lua`** (lines 8–58) and **`tree-sitter-textobjects.lua`** (all 136 lines):
  master-branch config that cannot run on `main`. Delete. See §6.1 before deleting textobjects —
  you probably want the plugin back, on its `main` branch.
- [ ] **`lsp/ts_ls.lua`** (~90 commented lines, `return {}`) and **`lsp/gopls.lua`** (only
  `filetypes`, which duplicates upstream and triggers "Unknown filetype gowork/gotmpl" warnings):
  delete both files. `vim.lsp.enable { 'ts_ls', 'gopls' }` then uses nvim-lspconfig's defaults
  unchanged. Keep a `lsp/<name>.lua` only when you override something.
- [ ] **`nvim-lspconfig.lua`**: the "What is LSP" essay (lines 11–35), the "old nvim 10" mapping
  block (104–128), and the 0.10 compat shim `client_supports_method` (131–142 — you are on 0.12,
  call `client:supports_method(...)` directly). Also `(vim.uv or vim.loop)` in `init.lua` and
  `snacks.lua`: `vim.uv` is fine everywhere now.
- [ ] **`none-ls.lua`**: installed and lazy-loaded on python, does nothing (no sources). Delete.
- [ ] **`tokyonight.lua`**: fully configured, never activated, yet `priority = 1000` makes it load
  at every startup. Delete, or keep with `lazy = true` as a documented fallback.
- [ ] **`basedpyright_c.lua:28-48`**: the `:LspInfo` replacement notes are already in
  `doc/cheatsheet.md`. Delete from the LSP file.
- [ ] **`doc/enhancements.md`** (559 lines): a review from the avante/lualine era; every item is
  either done or obsolete. Delete — `PLAN.md` is the living document.
- [ ] **`doc/keymaps.md`**: drifted. It documents Avante (removed), tree-sitter textobjects
  `af`/`if`/`ac`/`ic` (plugin returns `{}`, so these do **not** exist), and lacks `:Diff`,
  `:Cheatsheet`, `<F2>`/`<F3>`, `<leader>xp`, `<leader>gB/gl/gy/gL`. Either regenerate from
  `<leader>sk` output or trim it to the sections that `doc/cheatsheet.md` doesn't cover.
- [ ] **Repo root**: `package.json` (`{}`) and `package-lock.json` are untracked junk — delete.
  `keymaps.docx` / `usage.docx` are build outputs of `doc/generate_docs.sh` (which writes to the
  cwd, not `doc/`) — gitignored, fine, but fix the script to write into `doc/`. Move
  `test_kulala.http` and `getting commits from the kickstarter project.md` into `doc/`.
- [ ] **`.github/`**: the workflow is kickstart's and gated on
  `github.repository == 'nvim-lua/kickstart.nvim'`, so it never runs here. The issue / PR
  templates are kickstart's too. Delete the directory, or drop the `if:` so `stylua --check` runs
  on your PRs (after §2.2, otherwise it fails immediately). `README.md` is still the kickstart
  README — replace with a short description of *this* config and a pointer to `doc/`.
- [ ] **Plugin dir hygiene**: `~/.local/share/nvim/lazy/` still holds `codeium.vim` and
  `lualine.nvim`, and `lazy-lock.json` still lists codeium — run `:Lazy clean`. The empty
  `~/.local/share/nvim/site/pack/core/opt` triggers both a lazy.nvim and a `vim.pack` health
  warning — `rmdir -p` it. Add `rocks = { enabled = false }` to the lazy `setup` opts to silence
  the hererocks/luarocks health error (no plugin needs luarocks).

---

## 5. Consistency & naming

- [ ] **LSP file names vs upstream**: `rust_analyser.lua` (British spelling) and
  `basedpyright_c.lua` deliberately don't match nvim-lspconfig's names, so they get **none** of the
  upstream defaults. For basedpyright that means losing the shipped venv detection
  (`pythonPath` hook, `:LspPyrightSetPythonPath`) — you only override `settings.analysis`, which
  merges cleanly onto the default. Rename both to the upstream names (`rust_analyzer.lua`,
  `basedpyright.lua`), keep only the keys you actually change, and delete the copy-pasted
  `.luarc.json` comments (`gopls`, `rufflsp`, `rust_analyser` all carry lua_ls's comment;
  `rust_analyser` also carries ruff's python root markers). `rufflsp` → `ruff` for the same reason.
- [ ] **Plugin file names**: `kuala.lua` → `kulala.lua` ✅ renamed 2026-09-15; pick the plugin's own name as the
  convention (`todo-comments.lua`, `gitsigns.lua`).
- [ ] **which-key groups** (`which-key.lua:46-59`): `<leader>a` "[A]I [A]ssistant" is stale
  (avante gone), `<leader>j` "[J]ump" has no mappings (hop is commented out). Missing:
  `<leader>R` (kulala), `<leader>x` (execute lua / send to terminal).
- [ ] **Duplicate blame keys**: `<leader>gB` (snacks `git.blame_line`) and `<leader>hb`
  (gitsigns `blame_line`) do the same thing. Keep one.
- [ ] **Wrong descriptions**: `<leader>gb` says "Neogit see branches" but runs
  `:Telescope git_branches`; normal-mode `<C-t>` says "Out of terminal" but toggles it;
  `<leader>hu` says "undo stage hunk" but calls `stage_hunk` (gitsigns toggles now, so it works —
  fix the wording); `macros.lua:41` comment says register `j`, code sets `c`.
- [ ] **Telescope maps split across files**: `<leader>bl` and `<leader>gb` in `keymaps.lua`,
  the rest in `telescope.lua`. Group them (see also §3.5).
- [ ] **Tab navigation**: `<leader>bt*` is 3+ keystrokes. `<leader>t` is taken by [T]oggle;
  candidates are `<M-n>`/`<M-p>` or `gt`/`gT` (built-in, already work).
- [ ] **`options.lua` leftovers**: `autoread` (set again in `auto_reload_buffer.lua`, and true by
  default), `hlsearch`/`incsearch` (defaults), `completeopt` (blink manages its own menu),
  `lazyredraw` (deprecated; interacts badly with ui2/noice-style redraw) — remove all four.
  `vim.opt.path:append '**'` can hang `:find`/`gf` in big repos — keep knowingly or scope it.

---

## 6. Improvements worth doing

- [x] **6.1 Treesitter textobjects + node selection** — ✅ done 2026-09-15, differently from the
  sketch below: `nvim-treesitter-textobjects` (`main`) is installed only for its `textobjects.scm`
  queries; the objects are defined through `mini.ai`'s `gen_spec.treesitter` in `mini.lua`:
  `if`/`af` function, `ic`/`ac` class, and mini's builtin function-call object moved from `f` to
  `F`. Node-wise incremental selection is a new `lua/custom/treesitter_select.lua` (public API
  only, stack of ranges): `<CR>` selects the node under the cursor / expands to the parent,
  `<BS>` shrinks; `<CR>` falls back to the builtin in quickfix/help/oil/cmdwin. Reason for not
  using the 0.12 builtin `an`/`in`: mini.ai maps `an`/`in` ("around/inside next") and shadows
  them. Verified headlessly on Python: 7 expansions from an identifier up to the function body,
  3 shrinks back, `vif`/`vaf`/`vic`/`vac`/`viF`/`vaF` all correct, `vif` then `<CR>` reaches the
  whole `def` and `<BS>` returns to the body, `ci(` unchanged, `<CR>` in a quickfix window still
  jumps. *Original sketch kept below.*
  **Original:** Bring back treesitter textobjects (`af`/`if`/`ac`/`ic`, `]f`/`[f`) — they are
  documented in `doc/keymaps.md` and silently absent. The plugin has a `main` branch for the new
  nvim-treesitter:
  ```lua
  return {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    dependencies = 'nvim-treesitter/nvim-treesitter',
    config = function()
      require('nvim-treesitter-textobjects').setup { select = { lookahead = true } }
      local sel = require 'nvim-treesitter-textobjects.select'
      for k, q in pairs { af = '@function.outer', ['if'] = '@function.inner', ac = '@class.outer', ic = '@class.inner' } do
        vim.keymap.set({ 'x', 'o' }, k, function() sel.select_textobject(q, 'textobjects') end)
      end
    end,
  }
  ```
  Note `ac`/`ic` collide with nothing today (mini.ai uses `a`/`i` + its own targets), but check
  `:map ac` after adding.
- [ ] **6.2 Pick a picker direction** (carried over): telescope is live; snacks has a complete
  picker config in comments. Decide once — it unblocks §4 (`snacks.lua`), `<leader>bl`, and the
  dashboard actions (`Snacks.dashboard.pick` currently falls back to telescope). Snacks' health
  also notes `vim.ui.input` is not `Snacks.input` — verify interactively with
  `:checkhealth snacks`; if real, telescope-ui-select and snacks.input are fighting.
- [ ] **6.3 blink.cmp**: `fuzzy.implementation = 'prefer_rust_with_warning'` (the health warning
  "fuzzy lib not built" is the Lua fallback in action); consider enabling `friendly-snippets`.
- [ ] **6.4 obsidian.nvim**: the spec points at `epwalsh/obsidian.nvim`, whose last commit is
  2024-07-11 (checked in the installed clone). Development moved to
  `obsidian-nvim/obsidian.nvim`. Migrate the spec; the `workspaces` option is unchanged.
- [ ] **6.5 Track `lazy-lock.json`**: it is gitignored, so a fresh clone gets the latest of
  every plugin and the lock on disk still references codeium. Un-ignore it and commit it
  after `:Lazy clean`; it makes `clean.sh` + reinstall reproducible.
- [ ] **6.6 Docs workflow**: `doc/generate_docs.sh` is manual and writes to cwd. Either wire it
  into a pre-commit hook or drop the `.docx` output; `:Cheatsheet` already covers the daily need.
- [ ] **6.7 Quality-of-life plugins to consider** (low priority): `nvim-bqf` (quickfix,
  since `<M-j>/<M-k>` are your qf keys), `yanky.nvim` or the snacks `registers` picker,
  `nvim-treesitter-context`.

---

## 7. Priority order

1. **Now** — §2.1 treesitter highlighting (5 lines, biggest visible impact), §2.2 line endings,
   §2.3 indent options, §2.4 global conceallevel.
2. **This week** — rest of §2 (formatters, kulala keys, diagnostics list), §3.1–3.6 fragile code,
   tmux settings (§3.8).
3. **One cleanup session** — §4 dead-code sweep and §5 renames together; they touch the same
   files. Commit before, run `stylua .` and `:checkhealth` after.
4. **When convenient** — §6, starting with 6.1 (textobjects) and 6.2 (picker decision).

Re-verification checklist once §2 is done: open a `.py` via `<leader>sf` and run `:Inspect`
(expect `@…python` captures); `stylua --check .` clean; `:lua =vim.bo.shiftwidth` → 4;
`:lua =vim.wo.conceallevel` in a `.lua` buffer → 0; `:ConformInfo` in a `.ts` buffer shows an
available formatter.
