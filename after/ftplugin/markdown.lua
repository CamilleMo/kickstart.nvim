-- Runs for every markdown buffer, after Neovim's own ftplugin/markdown.lua.
-- Window-local (vim.wo[0][0]) so it never leaks to other filetypes: hides markup
-- (**bold**, [[links]], `code`) in notes. render-markdown.nvim raises it to 3 while
-- rendering and restores this value in insert mode.
vim.wo[0][0].conceallevel = 2
