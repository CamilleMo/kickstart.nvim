-- Provides the `textobjects.scm` treesitter queries (@function.inner, @class.outer, ...)
-- for every language. Nothing else is used from it: no setup(), no keymaps.
-- The textobjects themselves are defined with mini.ai (see mini.lua: if/af, ic/ac).
return {
  'nvim-treesitter/nvim-treesitter-textobjects',
  branch = 'main', -- the master branch only works with the old nvim-treesitter master branch
  dependencies = 'nvim-treesitter/nvim-treesitter',
  lazy = false, -- must be on the runtimepath before the first textobject query lookup
}
