-- Rich in-buffer markdown rendering (styled headings, drawn tables, bullets...)
-- https://github.com/MeanderingProgrammer/render-markdown.nvim
--
-- Enabled automatically for every markdown buffer (notes, README, :Cheatsheet).
-- obsidian.nvim's own UI is disabled in obsidian.lua so the markup is not rendered twice.
-- Toggle in a buffer with :RenderMarkdown toggle (or buf_disable / buf_enable).
return {
  'MeanderingProgrammer/render-markdown.nvim',
  dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
  ft = 'markdown',
  opts = {
    -- rendered in normal mode; insert mode shows the raw markup of the line being edited
    win_options = {
      -- keep the markdown conceallevel from after/ftplugin/markdown.lua when not rendering
      -- (the plugin's default reads the *global* value, which is 0)
      conceallevel = { default = 2, rendered = 3 },
    },
  },
}
