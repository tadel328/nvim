local o = vim.opt

o.number = true
o.relativenumber = true
o.mouse = "a"
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.termguicolors = true
o.showmode = false

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
-- Long lines wrap onto the next screen line instead of scrolling right
o.wrap = true
o.linebreak = true -- break at word boundaries, not in the middle of a word
o.breakindent = true -- wrapped part keeps the line's indentation
o.showbreak = "-> " -- marks where a line continues

o.ignorecase = true
o.smartcase = true
o.inccommand = "split"

o.splitright = true
o.splitbelow = true

o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 300

-- Set clipboard after startup so it does not slow down launch
vim.schedule(function()
  o.clipboard = "unnamedplus"
end)

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded" },
})

-- Floating input box (LSP rename, terminal rename, ...) instead of the command line
vim.ui.input = function(...)
  return require("config.input").input(...)
end
