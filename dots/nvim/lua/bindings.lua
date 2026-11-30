local function _(key, cmd, mode, opts)
  local options = { silent = true }
  if type(opts) == "table" then
    options = vim.tbl_extend("force", options, opts)
  end
  vim.keymap.set(mode, key, cmd, options)
end

-- Check if a binding if used, e.g.
-- :verbose nmap <c-f>


--- Tabs
-- This is complicated;
-- it has to run after plugins and filetype plugins.
local function is_bracket_map(lhs)
  return lhs:match('^[%[%]].') ~= nil
end

local function clear_bracket_maps(buf)
  for _, m in ipairs(vim.api.nvim_get_keymap('n')) do
    if is_bracket_map(m.lhs) then
      pcall(vim.keymap.del, 'n', m.lhs)
    end
  end
  if buf and vim.api.nvim_buf_is_valid(buf) then
    for _, m in ipairs(vim.api.nvim_buf_get_keymap(buf, 'n')) do
      if is_bracket_map(m.lhs) then
        pcall(vim.keymap.del, 'n', m.lhs, { buffer = buf })
      end
    end
  end
end

vim.api.nvim_create_autocmd({
  'VimEnter', 'FileType', 'BufEnter', 'LspAttach'
}, {
  group = vim.api.nvim_create_augroup('NoBracketMaps', { clear = true }),
  callback = function(ev)
    -- defer so other handlers for the same event have set their maps first
    vim.schedule(function() clear_bracket_maps(ev.buf) end)
  end,
})

vim.keymap.set('n', ']', '<cmd>tabnext<cr>')
vim.keymap.set('n', '[', '<cmd>tabprevious<cr>')


--- Prevent some motions from adding to the jumplist
vim.keymap.set({ "n" }, "gg", function()
  if vim.v.count == 0 then
    return ':keepjumps norm! gg<CR>'
  else
    --- Keep e.g. `10gg` working normally and adding
    --- to the jumplist.
    return 'gg'
  end
end, {
  remap = false,
  silent = true,
  expr = true,
})
_('G', ':keepjumps norm! G<cr>', { "n" })
_('n', ':keepjumps norm! n<cr>', { "n" })
_('N', ':keepjumps norm! n<cr>', { "n" })

_('D', 'dd', {"n"})

--- Jump between matching delimiters
_('m', '%', {"n", "x", "o"})

--- Easier jump to start
_('#', '^', {"n", "x", "o"})

--- Bind return to clear last search highlight.
_("<cr>", ":noh<cr>", { "n" })

--- Insert and go to new line above.
_("<s-cr>", "<esc>O", {"i", "n"})

--- Commenting
_("`", "gcc", { "n" }, { remap = true })
_("`", "gc", { "v" },  { remap = true })

--- Don't leave visual mode when changing indent
_(">", ">gv", { "x" })
_("<", "<gv", { "x" })

--- Easily restore last visual selection with `vv`
_("vv", "gv", { "n" })

--- Keep search results in the screen center
_("n", "nzz", { "n" })
_("N", "Nzz", { "n" })

--- Insert common strings
_('<c-t>', ' {<cr>}<Esc>O', { "i" })
_('<c-v>', 'println!("{:?}", );<Left><Left>', { "i" })
_('<c-b>', 'dbg!();<Left><Left>', { "i" })

--- Delete previous word
_('<s-backspace>', '<c-w>', { "i" })

--- Delete previous subword
_('<c-d>', '<esc>dmxi', { "i" }, { remap = true })

--- Splits
_("|", ":vsplit<cr>", { "n" })
_("_", ":split<cr>", { "n" })

--- Terminal
_("<Esc>", "<C-\\><C-n>", { "t" })

--- This is necessary to avoid nvim's default
--- bindings (set in `neovim/runtime/ftplugin/rust.vim`)
--- which conflict with some of my bindings.
vim.g.no_rust_maps = 1

--- Incremental selection in visual mode
_("q", "an", {"o", "x"}, { remap = true })
_("Q", "in", {"o", "x"}, { remap = true })
