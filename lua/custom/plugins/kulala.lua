-- HTTP client for *.http files
-- https://neovim.getkulala.net/
-- Keymaps are defined by kulala itself under <leader>R (global_keymaps) once the plugin is
-- loaded, i.e. after the first *.http / *.rest buffer is opened. Full list:
-- https://neovim.getkulala.net/docs/getting-started/default-keymaps
return {
  'mistweaverco/kulala.nvim',
  ft = { 'http', 'rest' },
  opts = {
    global_keymaps = true,
    global_keymaps_prefix = '<leader>R',
    kulala_keymaps_prefix = '',
  },
}
