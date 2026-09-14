-- lua/custom/options.lua
-- Centralized Neovim options configuration

local M = {}

function M.setup()
  -- Set <space> as the leader key
  -- See `:help mapleader`
  -- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]
  -- See `:help vim.o`
  -- For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- You can also add relative line numbers, to help with jumping.
  vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  -- Schedule the setting after `UiEnter` because it can increase startup-time.
  -- Remove this option if you want your OS clipboard to remain independent.
  -- See `:help 'clipboard'`
  vim.schedule(function()
    vim.o.clipboard = 'unnamedplus'
  end)
  -- install xclip for this to work

  -- Enable break indent
  vim.o.breakindent = true

  -- Save undo history
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  -- See `:help 'list'` and `:help 'listchars'`
  --
  -- Notice listchars is set using `vim.opt` instead of `vim.o`.
  -- It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  -- See `:help lua-options` and `:help lua-options-guide`
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  -- Indentation: 4 spaces everywhere by default (mostly Python).
  -- guess-indent overrides per file when the file already has a style, and .editorconfig files
  -- (e.g. this repo's 2-space Lua) override on top. Go files are re-tabbed by gofmt on save.
  vim.o.tabstop = 4 -- a real tab character is displayed 4 columns wide
  vim.o.shiftwidth = 4 -- one indent level (>>, <<, auto-indent) is 4 columns
  vim.o.softtabstop = 4 -- <Tab> / <BS> in insert mode move by 4 columns
  vim.o.expandtab = true -- <Tab> inserts spaces, never a tab character

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true

  -- to be able to use :find anyfileInProject.x we can add the recursive option to path
  vim.opt.path:append '**'

  -- set the window border to rounded
  vim.o.winborder = 'rounded'

  -- Faster macros and screen updates
  vim.o.lazyredraw = true

  -- Highlight all matches of the search pattern
  vim.o.hlsearch = true
  -- Show partial matches while typing
  vim.o.incsearch = true

  -- Persistent undo across sessions
  -- Unlike the default undodir, a custom one is NOT auto-created by Neovim:
  -- without the mkdir, undo history silently stops persisting on a fresh machine
  vim.o.undodir = vim.fn.stdpath 'data' .. '/undo'
  vim.fn.mkdir(vim.o.undodir, 'p')

  -- Disable swap files (using persistent undo instead)
  vim.o.swapfile = false

  -- Better completion experience (menuone: show even if one match, noselect: don't select automatically)
  vim.o.completeopt = 'menu,menuone,noselect'

  -- Show matching brackets when a closing bracket is typed
  vim.o.showmatch = true

  -- Reduce command line messages (append 'c' to suppress completion messages)
  vim.o.shortmess = vim.o.shortmess .. 'c'
end

return M
