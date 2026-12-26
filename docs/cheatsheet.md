# Custom Commands Cheatsheet

Quick reference for the custom additions of this config.
Full keymap reference: `docs/keymaps.md` (or `<leader>sk` to search keymaps live).
Press `<leader>` (Space) and wait for which-key. Some mappings appear only after a plugin loads or attaches to a buffer.

## User Commands

| Command | Description |
| ------------------------- | ----------------------------------------------------------------- |
| `:Diff [branch]` | Diff current file against a branch (completes git branches) |
| `:Diff` | Tries origin/HEAD, then local main or master, falling back to main |
| `:DiffMain` | Alias of `:Diff` with the default branch |
| `:Cheatsheet` | This window (content lives in `docs/cheatsheet.md`) |
| `:RenderMarkdown buf_toggle` | Toggle rendering in this buffer only; `:RenderMarkdown toggle` changes it globally |
| `:checkhealth vim.lsp` | The new `:LspInfo` — attached clients, root dirs, logs |
| `:ConformInfo` | Formatters for this buffer and whether they are found |
| `:Lazy` | Plugin manager (`:Lazy update`, `:Lazy clean`) |
| `:TSInstall <lang>` | Install a treesitter parser (the list lives in `init.lua`) |
| `:Inspect` / `:InspectTree` | Highlight captures under cursor / treesitter tree of the buffer |
| `:TodoTelescope` | List TODO / FIXME / NOTE comments of the project |
| `:DiffviewOpen` / `:DiffviewFileHistory %` | Diff of the working tree / history of the current file |
| `:Neogit` | Git status UI (`s` stage, `c` commit, `p` pull, `P` push, `?` help) |

## Function Keys

| Key | Description |
| ----- | ------------------------------------------------------ |
| `<F2>` | Insert empty line **below** (stays in normal mode) |
| `<F3>` | Insert empty line **above** (stays in normal mode) |

## Startup Macros (`macros.lua`)

| Register | Where | Description |
| -------- | -------- | ------------------------------------------------------------ |
| `@c` | js/ts | `console.log('<word>:', <word>);` for the word under cursor |
| `@a` | markdown | Append an "Action" block (title, Description, Notes) |
| `@d` | anywhere | Delete rest of line, keep current character (`lD`) |

`<leader>xp` (visual) — send the selection to the snacks terminal.

## Editing & Navigation

| Key | Mode | Description |
| ------------- | ------ | ------------------------------------------------ |
| `jk` | insert | Escape |
| `<Esc>` | normal | Clear search highlight |
| `H` / `L` | normal | First non-blank character / end of line |
| `J` / `K` | visual | Move selected lines down / up |
| `<C-h/j/k/l>` | normal | Move to the window left / below / above / right |
| arrows | normal | Disabled on purpose (use `hjkl`) |
| `s` / `S` | normal | Flash jump / Flash treesitter selection (`/` search also shows flash labels; `<C-s>` in cmdline toggles) |
| `<CR>` / `<BS>` | normal, visual | Enter selects a node or expands it; Backspace shrinks in Visual mode only |
| `]n` / `[n` | visual | Select next / previous sibling node (built-in) |
| `gcc` / `gc` | normal, visual | Toggle comment line / selection (built-in) |
| `-` | normal | Oil: open parent directory (edit the listing, `:w` to apply) |
| `:find <file>` | cmdline | Recursive `path` is set: finds any file in the project |

## Textobjects (mini.ai + treesitter)

| Key | Description |
| ------------- | ------------------------------------------------ |
| `vif` / `vaf` | Function body / whole function (signature and decorators included) |
| `vic` / `vac` | Class body / whole class |
| `viF` / `vaF` | Function *call* arguments / whole call |
| `ia` / `aa` | One argument of a call |
| `iq` / `aq` | Any quote; `ib` / `ab` any bracket |
| `ci<space>`, `ci_`, `ci,` … | Any non-letter is a delimiter: inside two of them |
| `il` / `al`, `in` / `an` | Last / next occurrence of the object (`cin(` = inside the next parens) |
| `v2i(` | Count = the 2nd enclosing pair; repeating `a)` in visual expands |
| `g[` / `g]` | Jump to the start / end of the surrounding object |
| `sa` / `sd` / `sr` | Surround add / delete / replace (`saiw)` wrap word in parens, `sd"`, `sr)'`) |

## Diagnostics & LSP

Diagnostics and quickfix shortcuts are global. The custom LSP navigation keys are buffer-local after a server attaches.

| Key | Description |
| ------------- | ------------------------------------------------ |
| `gl` | Line diagnostics in a float (`<C-w>d` is the built-in equivalent) |
| `]d` / `[d` | Next / previous diagnostic (built-in; `]D` / `[D` last / first) |
| `<leader>q` | All diagnostics into the quickfix list |
| `<M-j>` / `<M-k>` | Next / previous quickfix entry (`<leader>q`, `<C-q>` in telescope, `:grep` fill the list) |
| `grn` / `gra` | Rename symbol / code action (`gra` also works in Visual mode) |
| `grd` / `grD` / `grt` | Definition (Telescope) / declaration (LSP) / type definition (Telescope) |
| `grr` / `gri` | References / implementations (telescope) |
| `gO` / `gW` | Document symbols / workspace symbols (telescope) |
| `K` | Hover documentation (built-in) |
| `<leader>th` | Toggle inlay hints |
| `<leader>f` | Format buffer or selection (Conform; automatic saves skip formatting for C/C++, see `:ConformInfo`) |

## Completion (blink.cmp, insert mode)

| Key | Description |
| ------------- | ------------------------------------------------ |
| `<C-y>` | Accept the selected item (auto-imports if the server supports it) |
| `<C-n>` / `<C-p>` | Next / previous item |
| `<C-space>` | Open the menu, or the documentation of the selected item |
| `<C-e>` | Close the menu |
| `<C-k>` | Toggle signature help |
| `<Tab>` / `<S-Tab>` | Jump to the next / previous snippet placeholder |

## Search (telescope, `<leader>s`)

| Key | Description |
| ------------- | ------------------------------------------------ |
| `<leader>sf` / `<leader>sg` | Files / live grep in the project |
| `<leader>sw` | Grep the word under the cursor |
| `<leader>/` / `<leader>s/` | Fuzzy search in the current buffer / grep in open files |
| `<leader>s.` / `<leader>sr` | Recent files / resume the last search |
| `<leader><leader>` | Open buffers (same as `<leader>bl`) |
| `<leader>sd` | Diagnostics |
| `<leader>sh` / `<leader>sk` / `<leader>sc` | Help tags / keymaps / commands |
| `<leader>ss` | Pick any telescope picker |
| `<leader>sn` | Search files of this nvim config |
| inside telescope | `<C-q>` send results to quickfix, `<C-/>` (insert) or `?` (normal) list picker keys |

## Buffers & Tabs (`<leader>b`)

| Key | Description |
| ------------- | --------------------------------- |
| `<leader>bn` / `<leader>bb` | Next / previous buffer |
| `<leader>ba` | Alternate buffer (`:e #`) |
| `<leader>bl` | List buffers (telescope) |
| `<leader>bc` / `<leader>bw` | Close / write buffer |
| `<leader>be` | New empty buffer (`:w name` to save it) |
| `<leader>bt…` | Tabs: `n`ew, nex`t`, `p`rev, `c`lose, `o`pen buffer in tab, `1` first, `0` last, `<` / `>` move, `l`ist |

## Git (`<leader>g` and `<leader>h`)

| Key | Description |
| ------------- | ------------------------------------- |
| `<leader>gs` | Neogit status |
| `<leader>gc` / `<leader>gp` / `<leader>gP` | Neogit commit / pull / push |
| `<leader>gb` | Git branches (telescope) |
| `<leader>gB` | Blame current line (same as `<leader>hb`) |
| `<leader>gy` | Lazygit |
| `<leader>gl` / `<leader>gL` | Lazygit file history / cwd log |
| `]c` / `[c` | Next / previous hunk |
| `<leader>hs` / `<leader>hr` | Stage or unstage / reset hunk (also in Visual mode); `<leader>hu` also calls stage_hunk |
| `<leader>hS` / `<leader>hR` | Stage / reset the whole buffer |
| `<leader>hp` | Preview the hunk in a float |
| `<leader>hd` / `<leader>hD` | Diff the buffer against the index / last commit |
| `<leader>hm` | `:Diff` against the default branch |
| `<leader>tb` / `<leader>tD` | Toggle current-line blame / preview hunk inline |

## Terminal (snacks)

| Key | Description |
| ------------- | ------------------------------------------------ |
| `<C-t>` | Toggle the terminal (normal mode) / back to normal mode (in the terminal) |
| `<Esc><Esc>` | In the terminal: back to normal mode |
| `q` | In terminal normal mode: hide the terminal |
| `gf` | In terminal normal mode: open the file under the cursor in the editor |

## Obsidian (markdown notes of the vault, `OBSIDIAN_HOME`)

| Key / Command | Description |
| ------------- | ------------------------------------------------ |
| `<CR>` | Smart action: follow the link or toggle the checkbox under the cursor (overrides node selection in notes) |
| `gf` | Follow the `[[link]]` under the cursor |
| `<leader>ch` | Toggle checkbox |
| `]]` / `[[` | Next / previous heading (any markdown file) |
| `:ObsidianQuickSwitch` / `:ObsidianSearch` | Open a note by name / grep the vault |
| `:ObsidianNew`, `:ObsidianToday`, `:ObsidianYesterday` | New note / daily notes |
| `:ObsidianBacklinks`, `:ObsidianTags`, `:ObsidianTOC` | Backlinks, tags, outline of the current note |

## Misc

| Key | Description |
| ------------- | ------------------------------------------------ |
| `<leader>tL` | Toggle relative line numbers |
| `<leader>xl` / `<leader>xL` | Execute Lua line/selection / source the saved file |
| `<leader>R…` | kulala HTTP client: `s`end request, `a`ll, `r`eplay, `b` scratchpad… (after the first `.http` file) |
| `<leader>Q` | Force quit all (`:qa!`) |
| `:=expr` / `dd(x)` | Pretty-print a Lua value (snacks inspect), `bt()` backtrace |
| dashboard | At startup without a file: `f`iles, `g`rep, `r`ecent, `c`onfig, `?` this cheatsheet, `L`azy |

Press `q` or `<Esc>` to close this window.
