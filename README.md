# Neovim configuration

Personal [Kickstart](https://github.com/nvim-lua/kickstart.nvim)-based configuration
for **Neovim 0.13 on WSL**. Both leaders are **Space**. Open `:Cheatsheet`
or press `?` on the Snacks dashboard for the short reference.

## Setup

1. Check `nvim --version` in the shell you'll use. The UI2 settings in
   `lua/custom/extra_plugins_settings.lua` target 0.13.
2. Install Git, curl, tar, a C compiler, Make and the Tree-sitter CLI
   (0.26.1 or newer for the current nvim-treesitter). Install ripgrep for
   Telescope live grep. Select a Nerd Font in the terminal for icons.
3. Put this checkout at `~/.config/nvim` after backing up any existing config.
   To try a separate checkout at `~/.config/nvim-test`, run `NVIM_APPNAME=nvim-test nvim`.
4. Start Neovim with network access. `init.lua` bootstraps lazy.nvim, imports
   `lua/custom/plugins/` and requests Tree-sitter parsers. Let installation finish,
   restart, then inspect `:Lazy` and `:checkhealth`.

Optional tools: `lazygit` for Space g y, Pandoc for Word exports, and a working
clipboard provider for `unnamedplus` (see `:checkhealth vim.provider`).
For Obsidian, set `export OBSIDIAN_HOME="/path/to/vault"` before launching.
Without it, the plugin warns and disables itself; Markdown rendering still works.

## Language tools

Install the tools you use separately. Start Neovim in the project environment
(for example, `uv run nvim .` for Python). Check `:checkhealth vim.lsp` and
`:ConformInfo` in a source buffer.

| Language | Server command | Configured formatters, in order |
| --- | --- | --- |
| Lua | `lua-language-server` | `stylua` |
| Python | `basedpyright-langserver`, `ruff server` | Ruff import sorting, then Ruff formatting |
| Go | `gopls` | `goimports`, `gofmt` |
| TypeScript / TSX | `typescript-language-server` | `prettierd` or `prettier`, first available |
| JavaScript / JSX | `typescript-language-server` | LSP fallback |
| Rust | `rust-analyzer` | LSP fallback |

Space f formats manually. Conform also runs on save except in C and C++.
Where no formatter is available, it can fall back to an attached formatting
server unless the filetype disables fallback (TypeScript and TSX).

## Find your way around

| Task | Where to start |
| --- | --- |
| Find files, grep, search mappings | Space s f, Space s g, Space s k |
| Browse the parent directory | `-` opens Oil |
| Compare a file with a Git branch | `:Diff [branch]` or Space h m for the default branch |
| Send an HTTP request | Open an `.http` file such as `test_kulala.http`, then Space R s |
| Change defaults or shortcuts | [Options](lua/custom/options.lua), [keymaps](lua/custom/keymaps.lua), [macros](lua/custom/macros.lua) |
| Adjust language support | [LSP setup](lua/custom/plugins/nvim-lspconfig.lua), [server overrides](lsp/), [formatters](lua/custom/plugins/conform.lua) |

## Documentation and maintenance

- [Cheatsheet](docs/cheatsheet.md) · [Keymaps](docs/keymaps.md) · [Editing guide](docs/usage.md)
- [Configuration backlog](docs/plan/PLAN.md) · [0.13 migration plan](docs/plan/0.13_migration_plan.md)
- [Review changes from Kickstart](docs/getting%20commits%20from%20the%20kickstarter%20project.md)

Edit the Markdown sources by hand. From the repository root, run
`./docs/generate_docs.sh` to rebuild `docs/keymaps.docx` and `docs/usage.docx`.
Both exports are ignored by Git. Run `stylua --check .` to check Lua formatting.

**Reset only:** [scripts/clean.sh](scripts/clean.sh) deletes `~/.local/share/nvim/lazy`,
`~/.local/state/nvim/lazy` and `~/.cache/nvim`. It targets those default paths
even when `NVIM_APPNAME` is set. Close Neovim first. The next normal launch
reinstalls plugins; `lazy-lock.json` is local, not tracked by this repository.
