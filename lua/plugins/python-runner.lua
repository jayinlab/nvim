return {
  "akinsho/toggleterm.nvim",
  keys = {
    {
      "<leader>rp",
      function()
        local ok, toggleterm = pcall(require, "toggleterm")
        if not ok then
          vim.notify("toggleterm not available", vim.log.levels.ERROR)
          return
        end
        if not vim.g.__py_runner_toggleterm_setup then
          toggleterm.setup({
            start_in_insert = true,
            direction = "float",
            float_opts = { border = "rounded" },
          })
          vim.g.__py_runner_toggleterm_setup = true
        end
        local Terminal = require("toggleterm.terminal").Terminal

        local file = vim.api.nvim_buf_get_name(0)
        if not file or file == "" then
          return vim.notify("No file", vim.log.levels.WARN)
        end
        if not (vim.bo.filetype == "python" or file:match("%.py$")) then
          return vim.notify("Not a Python file", vim.log.levels.WARN)
        end
        if vim.bo.modified then vim.cmd.write() end

        local cmd = "python3 " .. vim.fn.shellescape(file)
        local term = Terminal:new({
          cmd = cmd,
          dir = vim.fn.fnamemodify(file, ":h"),
          direction = "float",
          float_opts = { border = "rounded" },
          close_on_exit = false,
          hidden = true,
        })
        term:toggle()
      end,
      desc = "Python: run (float term)",
    },
  },
}
