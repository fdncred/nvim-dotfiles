-- [[ Setting options ]]
-- See `:help vim.opt`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.opt.number = true

-- Enable true color support in the TUI
vim.opt.termguicolors = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
-- vim.opt.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
--
--  Clipboard provider detection probes several tools with executable(), and every
--  miss scans all of $PATH x $PATHEXT -- ~0.8s on Windows with a long PATH. So name
--  the provider up front (win32yank.exe ships in Neovim's own bin/ dir), and set the
--  option after the UI is up so it never delays the first screen.
if vim.fn.has 'win32' == 1 then
  vim.g.clipboard = 'win32yank'
end
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10

-- Register Nushell-related filetypes so LSP health checks recognize them.
vim.filetype.add {
	extension = {
		nu = 'nu',
		nuon = 'nuon',
	},
}

-- Configure Nushell integration.
vim.opt.shell = 'nu'
vim.opt.shellcmdflag = '--login --stdin --no-newline -c'
vim.opt.shellredir = 'out+err> %s'
vim.opt.shellquote = ''
vim.opt.shellxquote = ''
vim.opt.shellxescape = ''
vim.opt.shelltemp = false
vim.opt.shellpipe = "| complete | update stderr { ansi strip } | tee { get stderr | save --force --raw %s } | into record"
-- vim: ts=2 sts=2 sw=2 et
