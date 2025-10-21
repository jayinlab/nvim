-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Browser-like buffer workflow for LazyVim

local map = vim.keymap.set
local base = { noremap = true, silent = true }

-- 1) Buffer navigation with Tab / Shift-Tab
map("n", "<Tab>",   "<cmd>bnext<CR>",     vim.tbl_extend("force", base, { desc = "Next buffer" }))
map("n", "<S-Tab>", "<cmd>bprevious<CR>", vim.tbl_extend("force", base, { desc = "Prev buffer" }))

-- 2) Close buffer (Ctrl-w). Prefer mini.bufremove when available.
local close_buf = function(force)
  local ok, bufremove = pcall(require, "mini.bufremove")
  if ok then
    bufremove.delete(0, force or false)
  else
    vim.cmd(force and "bdelete!" or "bdelete")
  end
end
map("n", "<C-w>", function() close_buf(false) end, vim.tbl_extend("force", base, { desc = "Close buffer" }))

-- 3) New buffer (Ctrl-n)
map("n", "<C-n>", "<cmd>enew<CR>", vim.tbl_extend("force", base, { desc = "New empty buffer" }))

-- 4) (선택) '닫은 버퍼 다시 열기' = Ctrl-Shift-T (브라우저의 reopen closed tab)
--    마지막에 닫은 파일 경로를 기억했다가 존재하면 다시 엽니다.
local uv = vim.uv or vim.loop
_G.__last_closed_path = nil
vim.api.nvim_create_autocmd("BufWipeout", {
  callback = function(args)
    local path = vim.api.nvim_buf_get_name(args.buf)
    if path ~= "" then _G.__last_closed_path = path end
  end,
})
map("n", "<C-S-T>", function()
  local path = _G.__last_closed_path
  if path and path ~= "" and uv.fs_stat(path) then
    vim.cmd.edit(vim.fn.fnameescape(path))
  else
    vim.cmd.enew()
  end
end, vim.tbl_extend("force", base, { desc = "Reopen last closed buffer" }))

-- Go to definition: Alt + Enter
map("n", "<A-CR>", vim.lsp.buf.definition, { desc = "Go to Definition (Alt+Enter)" })
-- Go back: Ctrl + J
map("n", "<C-j>", "<C-o>", { desc = "Go back (Ctrl+J)" })
-- Go forward: Ctrl + L
map("n", "<C-l>", "<C-i>", { desc = "Go forward (Ctrl+L)" })
