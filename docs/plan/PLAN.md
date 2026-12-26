# Neovim configuration backlog

Open work from the September review, checked against the December 2026 configuration.
For multicursor, external reloads, UI2 settings and other release-specific changes,
see the [0.13 migration plan](0.13_migration_plan.md).

## 1. Protect editing workflows

- [ ] **Preserve registers.** In `lua/custom/macros.lua`, remove the example assignments to
  `q` and `d`. Keep the Markdown action (`@a`) and JS/TS log (`@c`) available without
  overwriting recorded macros. Check register contents after startup and after opening a JS file.
- [ ] **Send selections directly to the terminal.** `<leader>xp` currently yanks into `v`
  and feeds keys after opening Snacks. Read the selection with `getregion()` and send it to
  the terminal's job channel, not its buffer number. Test multiline text with both a new
  and an existing terminal; preserve the register and don't append an extra Enter.
- [ ] **Separate Flash and surround.** Flash uses `s` while mini.surround expects `sa`,
  `sd`, `sr`, etc. Try moving Flash to `<leader>j` and check Normal, Visual and
  operator-pending modes. Confirm a pause after `s` no longer triggers a jump.

## 2. Simplify startup and plugin loading

- [ ] Configure Flash search in `plugins/flash.lua` with `opts.modes.search.enabled`
  instead of calling `toggle()` at startup. Move `<leader>bl` and `<leader>gb` into
  `plugins/telescope.lua` so `keymaps.lua` doesn't need `telescope.builtin` at startup.
  Check `/`, the buffer picker and the branch picker after a fresh launch.
- [ ] Define `MiniTabline*` colors through Catppuccin's `custom_highlights` and apply the
  colorscheme once. Check `:colorscheme catppuccin` restores the custom colors. Lazy-load
  Tokyo Night if it's still useful as a fallback.
- [ ] Remove the Python-only `none-ls.lua` spec if no sources are needed. Confirm Conform
  formatting and Ruff diagnostics still work in a project environment.
- [ ] Evaluate moving `epwalsh/obsidian.nvim` to `obsidian-nvim/obsidian.nvim`.
  Check workspace discovery, links and note creation; keep render-markdown as the only renderer.
- [ ] Review `:Lazy clean` candidates, then consider tracking `lazy-lock.json` so a fresh
  clone can restore known plugin versions. Check the lockfile before committing it.

## 3. Inherit upstream LSP defaults

- [ ] Align the local `lsp/` files and `vim.lsp.enable` names in `lua/custom/plugins/nvim-lspconfig.lua`
  together: `basedpyright_c` to `basedpyright`, `rufflsp` to `ruff`, `rust_analyser` to
  `rust_analyzer`. Keep only intentional overrides. Check Python environment selection,
  Rust workspace roots and attached clients with `:checkhealth vim.lsp`.
- [ ] Drop the empty `lsp/ts_ls.lua` and unused `lua/custom/deno_and_typescript.lua`.
  Compare the `gopls` filetypes with upstream before removing that override. Verify Go
  and TypeScript attach in their own projects; enable `denols` only if needed.
- [ ] Replace the 0.10 compatibility helper with `client:supports_method()` and verify
  document highlights and inlay hints in a supporting client.

## 4. Keep the repository and key references current

- [ ] Trim unused Kickstart examples, commented Snacks mappings and obsolete LSP notes.
  Keep the Tree-sitter textobjects dependency: `mini.ai` uses its queries.
- [ ] Update which-key groups for unused `a` and `j` prefixes and the active `<leader>x`
  commands. Correct the Lua descriptions for `<leader>gb`, `<C-t>`, `<leader>hu` and
  `<leader>tD`. Compare `<leader>gB` with `<leader>hb` before dropping either.
- [ ] Replace the upstream-only formatting workflow with a `pull_request` workflow
  for this repository. Run `stylua --check .` locally and confirm the same check runs on a PR.
