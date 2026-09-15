-- https://github.com/stevearc/conform.nvim?tab=readme-ov-file#options
-- gx to go to the page :)
--
-- Formatter binaries are expected to come from the project environment
-- (`uv run nvim .` puts the venv's bin on $PATH; prettier is looked up in node_modules/.bin).
-- Nothing is installed globally by this config. When a configured formatter is missing,
-- check_formatters() below raises an ERROR notification (conform itself only complains when
-- *every* formatter of a filetype is missing; a missing one in a list is silently skipped).

-- one notification per session per (filetype, missing set), to avoid a toast on every save
local reported = {}

---@param bufnr integer
local function check_formatters(bufnr)
  local conform = require 'conform'
  local ft = vim.bo[bufnr].filetype
  local names = conform.formatters_by_ft[ft]
  if type(names) ~= 'table' then
    return
  end
  local missing, available = {}, 0
  for _, name in ipairs(names) do -- ipairs: skips option keys like stop_after_first / lsp_format
    local info = conform.get_formatter_info(name, bufnr)
    if info.available then
      available = available + 1
    else
      table.insert(missing, string.format('%s (%s)', name, info.available_msg or 'unavailable'))
    end
  end
  -- a stop_after_first list is a list of alternatives: one available is enough
  if #missing == 0 or (names.stop_after_first and available > 0) then
    return
  end
  local key = ft .. ':' .. table.concat(missing, ',')
  if reported[key] then
    return
  end
  reported[key] = true
  vim.notify(
    string.format(
      'conform: missing formatter for %s: %s\nInstall it in the project environment or edit conform.lua (:ConformInfo)',
      ft,
      table.concat(missing, ', ')
    ),
    vim.log.levels.ERROR
  )
end

return { -- Autoformat
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        check_formatters(0)
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  opts = {
    -- a formatter that ran and failed (bad exit code, syntax error in the file...) is reported
    notify_on_error = true,
    -- conform's own "Formatters unavailable for <ft> file" warning is off: check_formatters()
    -- above already raises an ERROR in that case (and names the missing binaries)
    notify_no_formatters = false,
    format_on_save = function(bufnr)
      -- Disable "format_on_save lsp_fallback" for languages that don't
      -- have a well standardized coding style. You can add additional
      -- languages here or re-enable it for the disabled ones.
      local disable_filetypes = { c = true, cpp = true }
      if disable_filetypes[vim.bo[bufnr].filetype] then
        return nil
      end
      check_formatters(bufnr)
      return {
        timeout_ms = 500,
        lsp_format = 'fallback',
      }
    end,
    formatters_by_ft = {
      lua = { 'stylua' },
      -- Conform runs the formatters of a list sequentially.
      -- ruff_organize_imports = `ruff check --fix --select=I001` (isort-compatible import sorting,
      -- honours [tool.ruff.lint.isort] of the project); ruff format does not sort imports itself.
      python = { 'ruff_organize_imports', 'ruff_format' },
      -- go install golang.org/x/tools/cmd/goimports@latest
      go = { 'goimports', 'gofmt' },
      -- stop_after_first: prettierd and prettier produce the same output, only run the available one
      -- (both are resolved from the project's node_modules/.bin first, then $PATH)
      typescript = { 'prettierd', 'prettier', stop_after_first = true, lsp_format = 'never' },
      typescriptreact = { 'prettierd', 'prettier', stop_after_first = true, lsp_format = 'never' },
      -- javascript = { "prettierd", "prettier", stop_after_first = true },
    },
  },
}
