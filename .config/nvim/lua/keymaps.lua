local keymap = Jili.keymap
--------------------------------------------------------------------------------
-- Source
--------------------------------------------------------------------------------

keymap("n", "<leader>X", "<cmd>source %<cr>", "Source current file")

--------------------------------------------------------------------------------
-- Movement
--------------------------------------------------------------------------------

-- Better j/k (respect count)
keymap("n", "j", [[(v:count > 1 ? 'm`' . v:count : 'g') . 'j']], { expr = true, desc = "Down (keep column)" })
keymap("n", "k", [[(v:count > 1 ? 'm`' . v:count : 'g') . 'k']], { expr = true, desc = "Up (keep column)" })

-- Scroll and center
keymap("n", "<C-d>", "<C-d>zz", "Scroll down")
keymap("n", "<C-u>", "<C-u>zz", "Scroll up")

-- Search and center
keymap("n", "n", "nzzzv", "Next search result")
keymap("n", "N", "Nzzzv", "Previous search result")

-- Line navigation
keymap({ "n", "x" }, "gh", "^", "Go to start of line")
keymap({ "n", "x" }, "gl", "$", "Go to end of line")

--------------------------------------------------------------------------------
-- Editing
--------------------------------------------------------------------------------

-- Delete without yanking
keymap("n", "x", '"_x', "Delete char (no yank)")
keymap("n", "c", '"_c', "Change (no yank)")
keymap("n", "C", '"_C', "Change to EOL (no yank)")

-- Paste without yanking in visual mode
keymap("x", "p", '"_dP', "Paste (no yank)")

-- Move lines up/down in visual mode
keymap("x", "J", ":m '>+1<cr>gv=gv", "Move lines down")
keymap("x", "K", ":m '<-2<cr>gv=gv", "Move lines up")

-- Stay in visual mode when indenting
keymap("x", "<", "<gv", "Indent left (keep sel)")
keymap("x", ">", ">gv", "Indent right (keep sel)")

--------------------------------------------------------------------------------
-- File
--------------------------------------------------------------------------------

keymap({ "i", "x", "n", "s" }, "<C-s>", function()
	if vim.bo.filetype == "minifiles" then
		MiniFiles.synchronize()
	else
		vim.cmd("write!")
	end

	if vim.fn.mode() ~= "n" then
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
	end
end, "Save file")
keymap("n", "<leader>sn", "<cmd>noautocmd w<cr>", "Save without auto-formatting")

--------------------------------------------------------------------------------
-- Buffer
--------------------------------------------------------------------------------

keymap("n", "]b", ":bnext<cr>", "Next buffer")
keymap("n", "[b", ":bprevious<cr>", "Previous buffer")
keymap("n", "<leader>bo", "<cmd>lua require('utils').close_other_buffers()<cr>", "Close other buffers")

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

keymap("n", "<leader>|", "<C-w>v", "Split vertically")
keymap("n", "<leader>-", "<C-w>s", "Split horizontally")

keymap("n", "<C-h>", ":wincmd h<cr>", "Window left")
keymap("n", "<C-j>", ":wincmd j<cr>", "Window down")
keymap("n", "<C-k>", ":wincmd k<cr>", "Window up")
keymap("n", "<C-l>", ":wincmd l<cr>", "Window right")

--------------------------------------------------------------------------------
-- Tab
--------------------------------------------------------------------------------

keymap("n", "<c-t><tab>", "<cmd>tabnew<cr>", "New tab")
keymap("n", "<c-t>d", "<cmd>tabclose<cr>", "Close tab")
keymap("n", "<c-t>o", "<cmd>tabonly<cr>", "Close other tabs")
keymap("n", "<c-t>]", "<cmd>tabnext<cr>", "Next tab")
keymap("n", "<c-t>[", "<cmd>tabprevious<cr>", "Previous tab")
keymap("n", "<c-t>l", "<cmd>tablast<cr>", "Last tab")
keymap("n", "<c-t>f", "<cmd>tabfirst<cr>", "First tab")

--------------------------------------------------------------------------------
-- Quickfix
--------------------------------------------------------------------------------

keymap("n", "<leader>xq", function()
	local success, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
	if not success and err then
		vim.notify(err, vim.log.levels.ERROR)
	end
end, "Toggle quickfix")
keymap("n", "[q", vim.cmd.cprev, "Previous quickfix")
keymap("n", "]q", vim.cmd.cnext, "Next quickfix")

--------------------------------------------------------------------------------
-- Misc
--------------------------------------------------------------------------------

-- Escape: clear search highlight
keymap({ "i", "n", "s" }, "<esc>", function()
	vim.cmd("noh")
	vim.schedule(function()
		vim.cmd("redrawstatus!")
	end)
	return "<esc>"
end, { expr = true, desc = "Escape and clear hlsearch" })

-- Disable space default behavior
keymap("n", "<Space>", "<Nop>")
keymap("x", "<Space>", "<Nop>")

-- Macro
keymap("n", "q", "<nop>")
keymap("n", "Q", "q", "Record macro")
keymap("n", "<M-q>", "Q", "Replay last register")

-- Comment
keymap("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", "Add comment below")
keymap("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", "Add comment above")

-- Diagnostics
keymap("n", "<leader>cd", vim.diagnostic.open_float, "Line diagnostics")

-- Toggle
keymap("n", "<leader>lw", "<cmd>set wrap!<cr>", "Toggle line wrap")

-- Messages
keymap("n", "<leader>ms", "<cmd>messages<cr>", "Messages history")

keymap("n", "<leader>R", "<cmd>:restart<cr>", "Restart Neovim")

keymap("n", "<leader>lg", function()
	local current_dir = vim.fs.root(0, ".git") or "."
	vim.system({ "tmux", "display-popup", "-w 100%", "-h 95%", "-E", "lazygit", "-p", current_dir })
end, "LazyGit")

local yank_path = function(modifier)
	local path = vim.fn.expand(modifier)
	vim.fn.setreg(vim.v.register, path)
end

keymap("n", "gy", function()
	yank_path("%:.")
end, "Yank relative path")
keymap("n", "gY", function()
	yank_path("%:p")
end, "Yank absolute path")
