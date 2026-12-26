# My Vim tutor

**Today's rule: make the edit yourself before you look up the keys.** If you
can describe the change but can't remember the command, give yourself ten
seconds. Then look up just the missing motion. Finish the edit, undo it, and
do it again without looking. The second attempt is the useful one.

This is a workbook for your Neovim 0.13 configuration, not a list to memorize.
The examples are meant to be broken. Start a fresh copy each time.

## Start here

Run this in a WSL shell. It uses your real plugins and mappings, but all the
editing happens in a new temporary directory. No need to commit practice edits.

```sh
practice=$(mktemp -d) &&
  cp ~/.config/nvim/docs/my_vimtutor.md "$practice/" &&
  (cd "$practice" && nvim my_vimtutor.md)
```

Already reading this in the original file? `:echo expand('%:p')` shows its
path. If it's under `.config/nvim/docs`, open the copy above before editing.

1. In the copy, run `:RenderMarkdown buf_disable` then `:setlocal conceallevel=0`.
   This makes punctuation, code fences and indentation visible. If a long line
   wraps, `gj` and `gk` move by screen row; `j` and `k` move by file line.
2. Type `/^## 01` and press Enter. Read the task. Search for `^DRILL 01` or
   just move down to the first line of the exercise. Begin in Normal mode,
   column one, unless told otherwise. Change **only the text between the fences**.
3. Check by eye against `/^TARGET 01` or use the optional checker below.
   Mark your place with `mt` before jumping to an answer, then type `` `t ``
   to come back. `Ctrl-O` also goes back through jumps; `Ctrl-I` goes forward.
4. `u` undoes one change. `Ctrl-R` redoes it. `:edit!` discards **all unsaved
   practice edits in this buffer**. `:q!` closes the copy without saving.
   No drill requires writing the workbook. Avoid Space Q: it force-quits every window.

**Notation:** `c` then `i` then `w` is written `ciw`. `<Esc>` is one key;
`<CR>` is Enter; `<C-v>` means hold Ctrl and press v; `<M-j>` means Alt+j.
`<leader>` is Space. In an answer, spaces inside backticks are literal. Keys
after `:` or a search end with Enter. If you see a completion menu and want
your own text, dismiss it with `<C-e>`. `jk` leaves Insert mode here.

### Pick a session, not a page count

| Time | What to do |
| --- | --- |
| 3 minutes | Do 01, 03 and 05. Redo the slowest one. |
| 10 minutes | Pick one row below; finish with one task you missed yesterday. |
| 20 minutes | Do a row, one real-buffer lab, and the mixed challenge in 18. |
| After a week away | Start with 18 cold. Choose the next drills based on where you stopped. |

| Rotation | Exercises | Question to answer before touching the keys |
| --- | --- | --- |
| A | 01–04 | Where can I land without tapping a direction repeatedly? |
| B | 05–08 | Can I express the edit as a verb and an object? |
| C | 09–12 | Should I repeat an edit, select a rectangle, or use a range? |
| D | 13–16 | How do I preserve text, transform a list and recover from a mistake? |
| E | 17–18 and labs | Can I do the same work in a real source buffer? |

## Optional: check and reset one drill

Skip this section if you'd rather compare by eye. For instant feedback, run
this **one Ex command** in the unedited copy. It runs only the Lua block
below. Don't use Space xL on this Markdown file; that sources the entire file.

```vim
:/^do -- tutor/,/^end -- tutor/lua
```

Alternatively, select from `do -- tutor` through `end -- tutor` inclusive
with `V`, then press Space x l. That's your custom **execute selected Lua**
mapping. Either route creates three commands for this buffer only:

- `:TutorGo 3` jumps to the first editable line of drill 03.
- `:TutorCheck` compares the current drill with its target, including spaces.
  Stand inside the exercise, not in the explanation. It shows the first difference.
- `:TutorReset` restores just this drill from the copy on disk. Don't save over
  the starting text if you want resets to keep working. `u` undoes a reset.

```lua
do -- tutor
  local buf = vim.api.nvim_get_current_buf()
  local original = vim.fn.readfile(vim.api.nvim_buf_get_name(buf))
  local function block(lines, label)
    local first
    for i, line in ipairs(lines) do
      if line == label then
        first = i + 2
      elseif first and i >= first and line == '```' then
        return first, i, vim.list_slice(lines, first, i - 1)
      end
    end
    error('Missing block: ' .. label .. '. Check the fences.')
  end
  local function command(name, action, nargs)
    vim.api.nvim_buf_create_user_command(buf, name, function(opts)
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      local id
      if opts.args ~= '' then
        id = ('%02d'):format(assert(tonumber(opts.args), 'Use a drill number'))
      else
        for i = vim.fn.line('.'), 1, -1 do
          id = lines[i]:match('^DRILL (%d%d)$')
          if id then break end
        end
      end
      if not id then print('Move inside a DRILL block first.'); return end
      local first, stop, actual = block(lines, 'DRILL ' .. id)
      if opts.args == '' and (vim.fn.line('.') < first or vim.fn.line('.') > math.max(first, stop - 1)) then
        print('Move inside the exercise or use :TutorGo ' .. id)
        return
      end
      action(id, first, stop, actual)
    end, { nargs = nargs, force = true })
  end
  local function jump(_, first)
    vim.api.nvim_win_set_cursor(0, { first, 0 })
    vim.cmd('normal! zz')
  end
  command('TutorGo', jump, 1)
  command('TutorReset', function(id, first, stop)
    local _, _, start = block(original, 'DRILL ' .. id)
    vim.api.nvim_buf_set_lines(buf, first - 1, stop - 1, false, start)
    jump(id, first)
  end, 0)
  command('TutorCheck', function(id, _, _, actual)
    local _, _, target = block(original, 'TARGET ' .. id)
    for i = 1, math.max(#actual, #target) do
      if actual[i] ~= target[i] then
        print(('Drill %s, row %d: got %s; want %s'):format(
          id, i, vim.inspect(actual[i]), vim.inspect(target[i])))
        return
      end
    end
    print('Drill ' .. id .. ' matches. Can you repeat it without the hint?')
  end, 0)
  print('Ready. Try :TutorGo 1')
end -- tutor
```

The checker compares results, not keystrokes. If your solution is different
and the text matches, it counts. If you delete a whole exercise including its
fences, use `u` before checking it.

## 01 — Stop, aim, correct

Fix `cxt`, remove the extra `!`, and finish with a period instead. Don't
retype the sentence. Say which of your edits will leave you in Normal mode.

DRILL 01
```text
The cxt sleeps!!
```

Before moving on, undo the punctuation change, redo it, and check again.
Try the exercise a second time without using Insert mode at all.

## 02 — Four ways into a line

Preserve the four spaces. Turn the first line into `    local count = 3`
and add a semicolon to the end of the second. Don't count columns.

DRILL 02
```text
    count = 3
    return count
```

Compare `0`, `H`, `L` and `g_`. Your Normal-mode `H` means `^`, not top
of screen; `L` means `$`. Try `I` and `A` without moving there first.
Experiment with `o`, `O`, F2 and F3, undoing each. Which two add a blank
line without putting you in Insert mode?

## 03 — Land on punctuation

Replace only the middle field with `staging`. Keep both separators. First
travel along the line with `w`, `b`, `e`, then `W` and `B`. Notice why a
punctuation motion is more predictable for this string.

DRILL 03
```text
orders|development-west|2026-12-01
```

Try `f|` and `t|` from column one. Where do you stop? Try `F|` and `T|`
from the end. Flash enhances character search in this config; `;` and `,`
can repeat or reverse the latest find. Use Esc to clear search highlighting.

## 04 — Vertical distance without counting taps

Remove the two consecutive debug lines. **First** look at the relative
number beside the first unwanted line. Use that number followed by `j`,
then one counted deletion. Afterward center the result with `zz`.

DRILL 04
```text
read input
validate schema
normalize keys
debug: print headers
debug: print payload
write output
```

Toggle relative numbers off and back on with Space t L. Try `gg`, `G`,
`Ctrl-D`, `Ctrl-U`, `Ctrl-O` and `Ctrl-I`. Return with `:TutorGo 4` or a mark.

## 05 — Verb + object, not backspace

Change `pending` to `ready` in both places without touching punctuation.
Start somewhere in the **middle** of the first word to be changed. Make the
first edit a repeatable unit. Use `.` exactly once for the second edit.

DRILL 05
```text
state = pending
next_state = pending
```

Think `c` = change, `i` = inside, `w` = word. Compare `ciw`, `cw`, `diw`
and `daw` on a reset copy. Which consumes a neighboring space? Which depends
on where you landed inside the word?

## 06 — Change contents, keep structure

Use three different delimiters as your targets. Set the label to `west`,
the call's arguments to `rows`, and the index to `0`. Keep all delimiters.

DRILL 06
```text
label = "old warehouse name"
total = sum(price, tax, fee)
first = values[last_index]
```

Before changing anything, preview the affected text with `vi"`, `vi)` or
`vi]`. Esc cancels the selection. Compare `va"` with `vi"`. If a quote or
bracket gets inserted twice, remember that autopairs handles opening delimiters.

## 07 — Surround without retyping

Wrap `customer_id` in parentheses **without inner spaces**. Remove the
quotes around `amount`. Replace the square brackets around `region` with
double quotes. Do this using mini.surround, not three substitutions.

DRILL 07
```text
customer_id
"amount"
[region]
```

Flash owns `s`, and mini.surround owns longer sequences starting with `s`.
Your `timeoutlen` is 300 ms. Decide on the sequence first and type the
two-key prefix together. If Flash labels appear unexpectedly, Esc and retry.

## 08 — Move the lines, not their contents

Move `validate` and `normalize` **as a pair** above `publish`. Don't use
cut and paste. Keep the order within the pair. After moving, leave Visual
mode and use `gv` to reselect the last selection.

DRILL 08
```text
extract
publish
validate
normalize
```

Your Visual `J` and `K` move the selected lines and reindent them. Normal
`J` joins two lines; Normal `K` may open hover help. Try `o` while selecting
to switch which end you are extending.

## 09 — Choose where to repeat

Change the first and last `draft` to `final`, **not** the one marked keep.
Avoid a global substitution. Use a search to choose each location and a dot
to replay the change.

DRILL 09
```text
report = draft
example = draft  # keep
export = draft
```

Bonus: repeat with `:s` over three lines and the confirmation flag. Practice
answering yes, no, yes. Which method would you trust across 400 lines?

## 10 — Edit a rectangle

Prefix all four names with `raw_`. Do it with one insertion, not a macro.
Then try the inverse: select the prefix on all rows and delete it in one go.

DRILL 10
```text
orders
items
payments
customers
```

Block Insert applies to the other rows **after** you leave Insert mode.
If `Ctrl-V` pastes from Windows instead, check the terminal shortcut or
try `Ctrl-Q` in Normal mode. Don't confuse it with Telescope's quickfix key.

## 11 — Bound a substitution

Rename the exact word `sku` to `product_id` on the two indented rows.
Leave `sku_old`, `sku_count` and the outer two rows unchanged. Inspect the
live preview before pressing Enter. Cancel once with Esc and try again.

DRILL 11
```text
legacy sku
  sku, sku_old, sku
  sum(sku_count) by sku
archive sku
```

The range decides **which lines**. Word boundaries decide **which text**.
The `g` flag means every match on each addressed line, not every line in the file.

## 12 — Reshape a list with captures

Turn each `name:type` into `type name,` on these three rows only. First
say which part belongs in capture 1. Try it once with very magic mode,
then again with ordinary Vim regex syntax.

DRILL 12
```text
order_id:bigint
amount:decimal
region:string
```

If it doesn't match, test just the pattern with `/` first. In `q:` you can
edit your previous command as text, then hit Enter to execute that line.
Check the range again before reusing an old command.

## 13 — Paste twice without losing the source

Copy the first line into both placeholder lines. Keep the original line
and the separator. Use a named register, then try again using the yank
register `0`. Don't use the system clipboard as your only backup.

DRILL 13
```text
region = west
replace me
---
replace me too
```

Inspect `:reg z 0 "` after a yank and again after a deletion. In this
configuration `unnamedplus` can change the system clipboard. Prefix an
unwanted delete with `"_` to discard it. Visual `P` is also worth trying.

## 14 — Record a motion that survives different lengths

Make each row a YAML list item by inserting `- ` at the beginning and
`: active` at the end. Record on row one and replay on the remaining three.
The recording should end at the **start of the next row**.

DRILL 14
```text
red
blue_team
x
operations
```

Use register `z` for recording. Your startup macros use `a`, `q` and `d`;
JS/TS buffers also set `c`. Inspect `:reg z` afterward. What happens if
you record a fixed number of `l` motions instead of moving to the end?

## 15 — Sort, deduplicate, recover

Sort only the four middle rows alphabetically and remove exact duplicates.
Don't move the heading or footer. Undo the whole operation once, inspect
the original, then redo. No need to leave Neovim.

DRILL 15
```text
BEGIN
west
east
north
east
END
```

Next, deliberately delete one row with `dd`. Undo, then make a different
edit. Run `:undolist`. Vim keeps branches of edit history. `g-` and `g+`
walk older/newer text states by time; `u` and `Ctrl-R` follow one branch.
Return to the target before checking.

## 16 — Multiple cursors, deliberately

Append ` NOT NULL` to these three SQL definitions. Try native multicursors
first, then reset and solve with `A` and dot. Notice which version takes
less thought. Don't add a second cursor at the primary cursor's final location.

DRILL 16
```text
order_id BIGINT
region STRING
amount DECIMAL
```

In 0.13, `Q` places a cursor. Use `QjQj` from the first row so two placed
cursors and your primary cursor cover three rows. After editing, **clear the
cursors before doing another exercise**. Your Ctrl-L moves to the right
split instead of clearing them. In this practice buffer, run:

```vim
:lua vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
```

Try `gQ` to restore the set, `]C` and `[C` to move between cursors, then
clear again. That command is not a permanent mapping. `:help mcursor-clear`
explains the namespace. Esc alone only leaves Insert mode or clears search here.

## 17 — Read the code before you change it

Someone added a debug call and inverted a business rule. Delete the debug
line, restore `>=` in the condition, and change the rejection reason to
`below minimum`. Keep the indentation and the `return True` path intact.

DRILL 17
```text
def accept(amount, minimum):
    print(amount)
    if amount < minimum:
        return True
    return "not enough"
```

Check your understanding without running anything: what should happen at
exactly the minimum? If a tool offered a full rewrite, what is the smallest
diff you would actually accept?

## 18 — Cold challenge: repair a query

Start a timer. Don't read the answers. Make these changes without retyping
the query. Then read your result aloud, line by line.

- Remove the debug projection, including its line.
- Rename the standalone `id` to `order_id` in the projection and filter,
  but leave `customer_id` alone.
- Read from `silver.orders` instead of `raw.orders`.
- Keep only rows with status `paid`. Keep the SQL quotes and semicolon.

DRILL 18
```text
SELECT
    id,
    debug_payload,
    customer_id
FROM raw.orders
WHERE id IS NOT NULL
  AND status = 'draft';
```

Do it a second time using a different method for the rename. On the third
attempt, explain every key as if you were reviewing someone else's change.
Speed is optional. Accidentally changing a column you meant to keep is not.

## Labs — use the rest of your configuration

These tasks are observed, not scored by `:TutorCheck`. Use the same temporary
session. The point is to move from a tiny edit to a whole workflow.

### Lab A — Hunt a target three ways

From this heading, find the word `kingfisher` in the sample **without**
touching the mouse. Try each route from the same mark.

```text
The heron stands near the reeds.
The kingfisher dives beneath the bridge.
The osprey circles above the river.
```

1. Set `ma` on the first bird. Search `/kingfisher`, press Enter and center
   with `zz`. Return with `` `a ``. Try `*` over a word and `n` / `N`.
2. Press `s`, type enough letters to see a unique Flash label, then type
   the displayed label. Labels are chosen at runtime, not part of the word.
3. Press Space `/`, type `dives`, and select the row in Telescope. Search
   again with Space s r. Which method works when the target isn't visible?

Now find `TutorReset` in the workbook using Space s g from the temporary
directory. Send matches to quickfix with Ctrl-Q in Telescope. Use Alt-j and
Alt-k to step through results, `:copen` to see them and `:cclose` to close.
If Alt is intercepted, try `:cnext` and `:cprevious`. Space q replaces the
list with diagnostics, so don't use it to reopen your grep results.

### Lab B — A buffer is not a window

1. Mark your location with `mb`. Run `:vsplit`. Change a word in one view;
   find the change in the other. Undo. The views share the text, not the cursor.
2. Move with Ctrl-h and Ctrl-l. Run `:split` on one side; use Ctrl-j and
   Ctrl-k. Equalize sizes with `Ctrl-w =`. Close only the new view with `:close`.
3. In one remaining view, run `:enew`, type a line, and `:write notes.txt`.
   Use Space Space to pick the tutor. Space b a takes you to the alternate
   file. `:ls` shows which buffer is current (`%`) and alternate (`#`).
4. Try Space b n, Space b b and Space b l. Find the tutor again. Space b t o
   opens the buffer in another tab; Space b t l lists tabs. Close that tab
   with Space b t c. Return to the marked position with `` `b ``.
5. From the practice copy, `-` opens Oil. Find `notes.txt`, open it, then
   return using the buffer picker. Don't write an Oil listing unless you
   intend to apply its file operations.

Pass when you can explain the difference between `:close`, `:bd` and
`:tabclose` without looking it up. If you closed the wrong view, use
`:ls` and `:buffer {number}` rather than reopening a duplicate file.

### Lab C — Put the parser to work

Use a **real Python buffer**, not the Markdown fence. Put the cursor on
`class Invoice:` below, type `V5j` and `"zy` to yank all six lines.
Run `:vnew invoice.py`, then `"zP`. If there is a trailing empty line,
that's fine. `:set filetype?` should say `python`.

```python
class Invoice:
    def total(self, rows):
        subtotal = sum(rows)
        return round(subtotal, 2)

sample = Invoice().total([10, 20])
```

1. On `subtotal` in the return statement, press Enter repeatedly. Predict
   each expansion before the next press. Backspace should shrink the selection.
2. From inside the method, compare `vif` with `vaf`, then `vic` with `vac`.
   Esc between trials. Lowercase `f` is the function definition; on `round`,
   try `viF` and `vaF` for the **call**. Use `via` on its second argument.
3. Try `vif` then Enter and Backspace. Your range stack should come back to
   the initial selection. `:InspectTree` shows the syntax behind those ranges.
   If nothing selects, check `:Inspect` and the Python parser (`:TSInstall python`).
4. Duplicate the return line with `yyp`, comment the copy with `gcc`, and
   remove it with `dd`. Select multiple lines with `Vj` and toggle `gc` twice.
5. Run `:ConformInfo`. With Ruff available, introduce extra spaces around
   `=` and use Space f. Check what changed before writing `:w`. Save may
   format again. The lesson is to distinguish your own edit from the formatter's.

### Lab D — Let the language server prove the change

Continue in `invoice.py`. `:checkhealth vim.lsp` should tell you whether
Basedpyright and Ruff are available. These steps need a server supporting
the operation; the config doesn't install the executables. If neither is
attached, do the rename manually with a scoped substitution instead.

1. On the use of `subtotal`, try `K`, `grd`, Ctrl-O and `grr`. Predict the
   definition and the number of uses before looking. Use `gO` for symbols.
2. Run `grn` to rename the local to `net_total`. Confirm both occurrences
   changed and `total` did not. Compare with `:2,4s/\<subtotal\>/net_total/g`.
   Don't apply both. Why is a symbol rename different from a text replacement?
3. Deliberately misspell one use. Wait for diagnostics. Use `gl`, `]d`,
   `[d`, Space s d and `gra`. Not every diagnostic has a code action.
   Space q collects diagnostics across buffers. Repair the typo yourself.
4. In Insert mode start typing `sub` or `net`. Use Ctrl-Space, Ctrl-n,
   Ctrl-p, Ctrl-y to accept, or Ctrl-e to dismiss. Try Ctrl-k inside a call.
   Tab and Shift-Tab move through snippet placeholders when a snippet is active.

Pass when the file has the intended names and no **new** diagnostics. A
formatter making a file look tidy doesn't prove the names resolve.

### Lab E — Inspect your own config without editing it

1. Space s n opens the config file picker even from the practice directory.
   Find `keymaps.lua`. Use Space `/` to search for `DiffMain`.
2. Find where `:Diff` chooses the default branch. What happens if `origin/HEAD`
   is missing? Read the fallback before checking the cheatsheet.
3. Try `:verbose nmap <C-l>`, `:verbose xmap J` and `:verbose nmap <CR>`.
   Which mappings are yours? Which can a filetype override? Use Space s k
   to find the binding for toggling relative numbers.
4. In the tutor copy again, run `:Cheatsheet`. Locate your terminal controls
   and close with `q`. Use Space s h to look up `text-objects`, `:help .`
   to study repeat, and `:help CTRL-O` to inspect the jump list.

### Lab F — Terminal, Lua and a review-only Git pass

In the temporary directory, open the Snacks terminal with Ctrl-t. Type
`pwd` and press Enter. Ctrl-t in terminal input returns to Normal mode;
`q` there hides the terminal. Reopen it. Try two quick Esc presses instead.
Practice sending the following **single harmless line** by selecting its
characters with `0v$h` or `0vg_`, then Space x p. Inspect the terminal
before pressing Enter; a linewise selection can include a newline.

```sh
printf 'practice only\n'
```

Back in the Markdown copy, put the cursor on the next line of Lua and
press Space x l. Predict both printed values. Use `:messages` if needed.

```lua
print(vim.bo.filetype, vim.o.scrolloff)
```

For Git, use a **separate** session: `cd ~/.config/nvim && nvim init.lua`.
This lab is read-only. Use Space g s for Neogit status and `q` to leave.
Find a tracked file with changes, then `]c` / `[c` to visit hunks, Space h p
for a preview, Space h d to compare against the index. `:diffoff!` exits
diff mode; close just the extra view. Space h m compares with the default
branch, not necessarily your last commit. Skip hunk navigation on a clean tree.
Explain the difference between **working tree, index, HEAD and default branch**.
No staging, resetting or committing is needed.

## Answer bank — one route, not the only route

Start on the first editable character position (column one of row one).
Use `:TutorReset` first if needed. Spaces **between** separate code spans
aren't typed. `<Esc>` and `<CR>` are keys, not text. After Ex commands
that move you outside a block, use `:TutorGo` with its number, then check.

### 01 — Replace versus delete

`fxra` finds the x and replaces it with a. `Lxr.` goes to the last
exclamation mark, deletes it, then replaces the remaining one with a period.

TARGET 01
```text
The cat sleeps.
```

### 02 — Use the ends

`Ilocal <Esc>` then `jA;<Esc>`. The space after `local` matters.
F2 inserts below and F3 above without changing mode.

TARGET 02
```text
    local count = 3
    return count;
```

### 03 — Stop before the next separator

`f|lct|staging<Esc>`. `f|` lands on the first separator; `l` enters
the field. `ct|` changes up to, but not including, the next separator.

TARGET 03
```text
orders|staging|2026-12-01
```

### 04 — A count modifies the next command

`3j2dd` then `zz`. The first count moves; the second deletes whole lines.

TARGET 04
```text
read input
validate schema
normalize keys
write output
```

### 05 — Make dot useful

`fp2lciwready<Esc>` then `jL.`. Dot repeats the **change**, not the
travel. `ciw` works even when the second cursor lands at the end of the word.

TARGET 05
```text
state = ready
next_state = ready
```

### 06 — Change inside

`f"lci"west<Esc>` then `j0f(lci)rows<Esc>` then `j0f[lci]0<Esc>`.
Try `ciq` for the quote or `cib` for a bracket pair using mini.ai.

TARGET 06
```text
label = "west"
total = sum(rows)
first = values[0]
```

### 07 — Add, delete, replace

`saiw)` then `j0lsd"` then `j0lsr]"`. The closing parenthesis as
the output delimiter avoids padding. Compare with `saiw(` after a reset.

TARGET 07
```text
(customer_id)
amount
"region"
```

### 08 — Linewise selection

`2jVjK<Esc>`. The `K` mapping reselects and reindents; Esc ends the selection.

TARGET 08
```text
extract
validate
normalize
publish
```

### 09 — Skip one

`/draft<CR>` then `ciwfinal<Esc>` then `nn.`. Alternative from row one:
`:.,+2s/draft/final/gc` then Enter, `y`, `n`, `y`.

TARGET 09
```text
report = final
example = draft  # keep
export = final
```

### 10 — One column, many rows

`<C-v>3jIraw_<Esc>`. Pause after Esc. To delete the prefix, start at
the top left again and use `<C-v>3j3ld`. The initial column counts as one.

TARGET 10
```text
raw_orders
raw_items
raw_payments
raw_customers
```

### 11 — Only what you selected

`jVj` then `:s/\<sku\>/product_id/g` and Enter. Vim inserts `'<,'>`
when you press `:` in Visual mode; don't type the range twice.

TARGET 11
```text
legacy sku
  product_id, sku_old, product_id
  sum(sku_count) by product_id
archive sku
```

### 12 — Capture, reorder, punctuate

From row one use `:.,+2s/\v^(\w+):(\w+)$/\2 \1,/` and Enter.
Without `\v`: `:.,+2s/^\(\w\+\):\(\w\+\)$/\2 \1,/`.

TARGET 12
```text
bigint order_id,
decimal amount,
string region,
```

### 13 — Control the register

`"zyy` then `jV"zP` then `2jV"zP`. Alternative: `yy` then `jV"0P`
then `2jV"0P`. A named register makes the source explicit. Recording the
next macro into `z` will replace its contents.

TARGET 13
```text
region = west
region = west
---
region = west
```

### 14 — Make the end position the next start

`qzI- <Esc>A: active<Esc>j0q` then `3@z`. Don't record a search for
the literal word `red`. The movement to the next row is part of the macro.
After the last replay you're on the closing fence; move up before checking.

TARGET 14
```text
- red: active
- blue_team: active
- x: active
- operations: active
```

### 15 — Use a filter with a small scope

`jV3j` then `:sort u` and Enter. `u` as a sort flag means unique;
`u` back in Normal mode means undo. Press Ctrl-R to redo.

TARGET 15
```text
BEGIN
east
north
west
END
```

### 16 — Compare simultaneous and sequential edits

`QjQjA NOT NULL<Esc>` then clear the cursors as shown in exercise 16.
Without multicursors: `A NOT NULL<Esc>j.j.`. Dot is particularly useful
if you might skip a row.

TARGET 16
```text
order_id BIGINT NOT NULL
region STRING NOT NULL
amount DECIMAL NOT NULL
```

### 17 — Three small changes

`jdd` leaves you on the condition. `0f<r>a=<Esc>` changes `<` to `>=`.
`2j0f"lci"below minimum<Esc>` fixes the reason. Equality now returns True.

TARGET 17
```text
def accept(amount, minimum):
    if amount >= minimum:
        return True
    return "below minimum"
```

### 18 — Keep the scope small

`2jdd` removes the debug line. `k` lands on the first projection. From
there run `:.,+3s/\<id\>/order_id/g` and Enter. The last changed row is
the filter. `k0wciwsilver<Esc>` changes the source schema. Finish with
`2jLhhci'paid<Esc>` (end of line, back past the semicolon and quote).
Or change the first `id` with `ciw`, search for the
second standalone `id` and repeat with dot.

TARGET 18
```text
SELECT
    order_id,
    customer_id
FROM silver.orders
WHERE order_id IS NOT NULL
  AND status = 'paid';
```

## Close the loop

Before you finish, pick one line you changed and put it back by hand.
Now reproduce the change without looking. If you needed a hint, start
tomorrow there. Keep the record somewhere other than the disposable copy.

```text
Date | Drill | What I reached for | What worked | Retry next time
     |       |                    |             |
```

Once a week, take a small real change that you would normally delegate.
Read it, predict the diff, make it yourself and review it. Use assistance
afterward to critique the result rather than to type the first version.
The useful measure is whether you can still make and explain the edit tomorrow.

For lookup between sessions: [cheatsheet](cheatsheet.md),
[full mappings](keymaps.md), [editing guide](usage.md).
