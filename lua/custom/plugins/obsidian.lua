local obsidian_vault = os.getenv 'OBSIDIAN_HOME'
if not obsidian_vault then
  vim.notify("Environment variable 'OBSIDIAN_HOME' is not set, obsidian.nvim is disabled.", vim.log.levels.WARN)
end

return {
  'epwalsh/obsidian.nvim',
  -- without a vault path the plugin would error on setup, so disable it entirely
  enabled = obsidian_vault ~= nil,
  version = '*', -- recommended, use latest release instead of latest commit
  lazy = true,
  ft = 'markdown',
  -- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
  -- event = {
  --   -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
  --   -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/**.md"
  --   "BufReadPre path/to/my-vault/**.md",
  --   "BufNewFile path/to/my-vault/**.md",
  -- },
  dependencies = {
    -- Required.
    'nvim-lua/plenary.nvim',

    -- see below for full list of optional dependencies 👇
  },
  opts = {
    workspaces = {
      {
        name = 'main',
        path = obsidian_vault,
      },
    },

    -- render-markdown.nvim renders markdown (see render-markdown.lua); obsidian's own UI
    -- would render the same markup a second time. conceallevel for markdown lives in
    -- after/ftplugin/markdown.lua
    ui = { enable = false },

    -- see below for full list of options 👇
  },
}
