-- Incremental selection by treesitter node.
--   <CR>  normal mode: select the smallest node under the cursor
--   <CR>  visual mode: expand to the nearest strictly larger ancestor node
--   <BS>  visual mode: shrink back to the previous selection
-- Only public API is used (vim.treesitter.get_node, TSNode:parent/range).
-- The history is a stack of *ranges* (not nodes), so it survives buffer edits and a selection
-- made by other means (vif, mouse...) becomes the base of the next expansion.

local M = {}

---@alias Range { [1]: integer, [2]: integer, [3]: integer, [4]: integer } 0-based: start row, start col, end row, end col (exclusive)

---@type table<integer, Range[]>
local stacks = {}

local function same(a, b)
  return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] and a[4] == b[4]
end

-- true if `outer` contains `inner` (both ranges)
local function contains(outer, inner)
  local starts_before = outer[1] < inner[1] or (outer[1] == inner[1] and outer[2] <= inner[2])
  local ends_after = outer[3] > inner[3] or (outer[3] == inner[3] and outer[4] >= inner[4])
  return starts_before and ends_after
end

-- current visual selection as a Range
---@return Range
local function visual_range()
  local v, c = vim.fn.getpos 'v', vim.fn.getpos '.'
  local sl, sc, el, ec = v[2], v[3], c[2], c[3]
  if sl > el or (sl == el and sc > ec) then
    sl, sc, el, ec = el, ec, sl, sc
  end
  if vim.fn.mode() == 'V' then
    return { sl - 1, 0, el - 1, #vim.fn.getline(el) }
  end
  return { sl - 1, sc - 1, el - 1, ec } -- getpos col is 1-based inclusive -> 0-based exclusive
end

---@param r Range
local function select_range(r)
  local sr, sc, er, ec = r[1], r[2], r[3], r[4]
  if ec == 0 and er > sr then -- node ends at the start of a line: end on the previous line
    er = er - 1
    ec = #vim.fn.getline(er + 1)
  end
  if vim.fn.mode():match '[vV\22]' then
    vim.cmd 'normal! \27' -- leave visual mode so `v` starts a fresh charwise selection
  end
  vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
  vim.cmd 'normal! v'
  vim.api.nvim_win_set_cursor(0, { er + 1, math.max(ec - 1, 0) })
end

---@param node TSNode
---@return Range
local function node_range(node)
  local sr, sc, er, ec = node:range()
  return { sr, sc, er, ec }
end

-- smallest node whose range strictly contains `r`
---@param r Range
---@return TSNode?
local function enclosing_node(r)
  local node = vim.treesitter.get_node { pos = { r[1], r[2] }, ignore_injections = false }
  while node do
    local nr = node_range(node)
    if contains(nr, r) and not same(nr, r) then
      return node
    end
    node = node:parent()
  end
  return nil
end

function M.available()
  return vim.bo.buftype == '' and vim.fn.getcmdwintype() == '' and pcall(vim.treesitter.get_parser)
end

function M.expand()
  local buf = vim.api.nvim_get_current_buf()
  local range
  if vim.fn.mode():match '[vV\22]' then
    local current = visual_range()
    local stack = stacks[buf]
    if not stack or #stack == 0 or not same(stack[#stack], current) then
      stacks[buf] = { current } -- selection made by other means: it becomes the base
    end
    local node = enclosing_node(current)
    if not node then
      return -- already at the root
    end
    range = node_range(node)
  else
    local node = vim.treesitter.get_node()
    if not node then
      return
    end
    stacks[buf] = {}
    range = node_range(node)
  end
  table.insert(stacks[buf], range)
  select_range(range)
end

function M.shrink()
  local buf = vim.api.nvim_get_current_buf()
  local stack = stacks[buf]
  if not stack or #stack == 0 then
    return
  end
  table.remove(stack)
  if #stack == 0 then
    vim.cmd 'normal! \27'
    return
  end
  select_range(stack[#stack])
end

vim.keymap.set('n', '<CR>', function()
  if not M.available() then
    return '<CR>' -- quickfix, help, oil, cmdline window...: keep the builtin behaviour
  end
  return '<Cmd>lua require("custom.treesitter_select").expand()<CR>'
end, { expr = true, desc = 'Treesitter: select node under cursor' })

vim.keymap.set('x', '<CR>', function()
  if not M.available() then
    return '<CR>'
  end
  return '<Cmd>lua require("custom.treesitter_select").expand()<CR>'
end, { expr = true, desc = 'Treesitter: expand selection to parent node' })

vim.keymap.set('x', '<BS>', M.shrink, { desc = 'Treesitter: shrink selection to previous node' })

return M
