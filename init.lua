vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.wrap = false
vim.opt.ignorecase = true
vim.opt.termguicolors = true
-- Set <space> as the leader key
-- See `:h mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '

-- OPTIONS
--
-- See `:h vim.o`
-- NOTE: You can change these options as you wish!
-- For more options, you can see `:h option-list`
-- To see documentation for an option, you can use `:h 'optionname'`, for example `:h 'number'`
-- (Note the single quotes)

vim.o.number = true -- Show line numbers in a column.

-- Show line numbers relative to where the cursor is.
-- Affects the 'number' option above, see `:h number_relativenumber`.
vim.o.relativenumber = true

-- Sync clipboard between OS and Neovim. Schedule the setting after `UIEnter` because it can
-- increase startup-time. Remove this option if you want your OS clipboard to remain independent.
-- See `:h 'clipboard'`
vim.api.nvim_create_autocmd('UIEnter', {
  callback = function()
    vim.o.clipboard = 'unnamedplus'
  end,
})

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.cursorline = true -- Highlight the line where the cursor is on.
vim.o.scrolloff = 10 -- Keep this many screen lines above/below the cursor.
vim.o.list = true -- Show <tab> and trailing spaces.

-- If performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s). See `:h 'confirm'`
vim.o.confirm = true

-- KEYMAPS
--
-- See `:h vim.keymap.set()`, `:h mapping`, `:h keycodes`

-- Use <Esc> to exit terminal mode
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')

-- Map <A-j>, <A-k>, <A-h>, <A-l> to navigate between windows in any modes
vim.keymap.set({ 't', 'i' }, '<A-h>', '<C-\\><C-n><C-w>h')
vim.keymap.set({ 't', 'i' }, '<A-j>', '<C-\\><C-n><C-w>j')
vim.keymap.set({ 't', 'i' }, '<A-k>', '<C-\\><C-n><C-w>k')
vim.keymap.set({ 't', 'i' }, '<A-l>', '<C-\\><C-n><C-w>l')
vim.keymap.set({ 'n' }, '<A-h>', '<C-w>h')
vim.keymap.set({ 'n' }, '<A-j>', '<C-w>j')
vim.keymap.set({ 'n' }, '<A-k>', '<C-w>k')
vim.keymap.set({ 'n' }, '<A-l>', '<C-w>l')

-- AUTOCOMMANDS (EVENT HANDLERS)
--
-- See `:h lua-guide-autocommands`, `:h autocmd`, `:h nvim_create_autocmd()`

-- Highlight when yanking (copying) text.
-- Try it with `yap` in normal mode. See `:h vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  callback = function()
    vim.hl.on_yank()
  end,
})

-- USER COMMANDS: DEFINE CUSTOM COMMANDS
--
-- See `:h nvim_create_user_command()` and `:h user-commands`

-- Create a command `:GitBlameLine` that print the git blame for the current line
vim.api.nvim_create_user_command('GitBlameLine', function()
  local line_number = vim.fn.line('.') -- Get the current line number. See `:h line()`
  local filename = vim.api.nvim_buf_get_name(0)
  print(vim.system({ 'git', 'blame', '-L', line_number .. ',+1', filename }):wait().stdout)
end, { desc = 'Print the git blame for the current line' })

-- NOTEBOOKS (.ipynb): PYTHON ENVIRONMENT
--
-- Neovim's own Python environment. Create it once per machine:
--   python3 -m venv ~/.local/share/nvim/venv
--   ~/.local/share/nvim/venv/bin/pip install pynvim jupyter_client jupytext nbformat ipykernel pillow
-- then restart, run `:UpdateRemotePlugins`, and restart again.
local nvim_venv_bin = vim.fn.expand('~/.local/share/nvim/venv/bin')
if vim.fn.executable(nvim_venv_bin .. '/python') == 1 then
  vim.g.python3_host_prog = nvim_venv_bin .. '/python'
  vim.env.PATH = vim.env.PATH .. ':' .. nvim_venv_bin -- So the jupytext command is found
end
vim.g.molten_virt_text_output = true -- Show output below the cell
vim.g.molten_auto_image_popup = true -- Open plots in an external image viewer

-- PLUGINS
--
-- See `:h :packadd`, `:h vim.pack`

-- Add the "nohlsearch" package to automatically disable search highlighting after
-- 'updatetime' and when going to insert mode.
vim.cmd('packadd! nohlsearch')
-- Install third-party plugins via "vim.pack.add()".
vim.pack.add({
  -- Quickstart configs for LSP
  'https://github.com/neovim/nvim-lspconfig',
  -- Fuzzy picker
  'https://github.com/ibhagwan/fzf-lua',
  -- Autocompletion
  'https://github.com/nvim-mini/mini.completion',
  -- Enhanced quickfix/loclist
  'https://github.com/stevearc/quicker.nvim',
  -- Git integration
  'https://github.com/lewis6991/gitsigns.nvim',
  -- File tree, with per-filetype icons (icons require a Nerd Font in the terminal)
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/nvim-tree/nvim-tree.lua',
  -- Jupyter notebooks: run code in a kernel, and open .ipynb files as Python
  'https://github.com/benlubas/molten-nvim',
  'https://github.com/GCBallesteros/jupytext.nvim',
  -- Color scheme
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
})

-- Set the color scheme before the other plugins, so they pick up its colors.
-- Flavours: latte (light), frappe, macchiato, mocha (darkest)
require('catppuccin').setup {
  flavour = 'mocha',
  integrations = { nvimtree = true, gitsigns = true, fzf = true },
}
vim.cmd.colorscheme('catppuccin-mocha')

require('fzf-lua').setup { fzf_colors = true }
require('mini.completion').setup {}
require('quicker').setup {}
require('gitsigns').setup {}
require('nvim-web-devicons').setup {}
require('nvim-tree').setup {
  renderer = {
    group_empty = true, -- Show chains of single-child folders on one line
    highlight_git = 'name', -- Color file names by git status
    indent_markers = { enable = true },
    icons = {
      git_placement = 'after',
      glyphs = {
        git = {
          unstaged = 'M',
          staged = 'S',
          unmerged = '!',
          renamed = 'R',
          untracked = 'U',
          deleted = 'D',
          ignored = '',
        },
      },
    },
  },
}
vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeToggle<CR>', { desc = 'Toggle file tree'})

-- Open .ipynb files as Python with `# %%` cell markers (needs the jupytext command)
if vim.fn.executable('jupytext') == 1 then
  require('jupytext').setup {
    style = 'percent',
    output_extension = 'py',
    force_ft = 'python',
  }
end

-- Run the `# %%` cell under the cursor
local function run_cell()
  if vim.fn.exists('*MoltenEvaluateRange') == 0 then
    vim.notify('Molten is not registered: run :UpdateRemotePlugins and restart', vim.log.levels.WARN)
    return
  end
  local first = vim.fn.search('^# %%', 'bcnW') + 1
  local next_cell = vim.fn.search('^# %%', 'nW')
  local last = next_cell == 0 and vim.fn.line('$') or next_cell - 1
  if first <= last then
    vim.fn.MoltenEvaluateRange(first, last)
  end
end

vim.keymap.set('n', '<leader>mi', '<cmd>MoltenInit<CR>', { desc = 'Notebook: start kernel' })
vim.keymap.set('n', '<leader>mc', run_cell, { desc = 'Notebook: run cell' })
vim.keymap.set('n', '<leader>ml', '<cmd>MoltenEvaluateLine<CR>', { desc = 'Notebook: run line' })
vim.keymap.set('x', '<leader>mr', ':<C-u>MoltenEvaluateVisual<CR>gv', { desc = 'Notebook: run selection' })
vim.keymap.set('n', '<leader>mo', '<cmd>noautocmd MoltenEnterOutput<CR>', { desc = 'Notebook: enter output' })
