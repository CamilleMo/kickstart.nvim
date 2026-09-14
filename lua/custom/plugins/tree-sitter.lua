-- nvim-treesitter (main branch, Neovim 0.12)
-- NOTES: Install tree-sitter-cli with cargo: cargo install --locked tree-sitter-cli
-- Parsers are installed from init.lua via require('nvim-treesitter').install { ... }
--
-- On the main branch the plugin only manages parsers: it does NOT enable highlighting,
-- indentation or folds for you (the old `highlight = { enable = true }` module is gone).
-- Without the autocmd below only the file passed on the command line (started by
-- snacks.quickfile) and lua/markdown/help/query (started by their runtime ftplugins)
-- get treesitter highlighting; everything opened later falls back to regex syntax.
return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
      desc = 'Enable treesitter highlighting and indentation when a parser is available',
      callback = function(ev)
        -- vim.treesitter.start errors when no parser exists for the filetype: skip silently
        if not pcall(vim.treesitter.start, ev.buf) then
          return
        end
        -- treesitter-based indentation (falls back to the legacy indentexpr for filetypes without indent queries)
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        -- treesitter folds, opt-in: uncomment to try (all folds start open thanks to foldlevel)
        -- vim.wo[0][0].foldmethod = 'expr'
        -- vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        -- vim.wo[0][0].foldlevel = 99
      end,
    })
  end,
}

-- The former master-branch config (ensure_installed / highlight / indent / incremental_selection
-- modules) has been removed: it cannot run on the main branch. Incremental selection is built into
-- Neovim 0.12: `an` / `in` (parent / child node) and `]n` / `[n` (siblings) in visual mode.
