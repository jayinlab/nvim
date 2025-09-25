
return {
  "akinsho/toggleterm.nvim",
  version = "*",
  config = function()
    require("toggleterm").setup({
      direction = "float",
      close_on_exit = true,
      start_in_insert = true,
      auto_scroll = true,
      })
  end,
}
