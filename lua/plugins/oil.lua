
return {
  "stevearc/oil.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },

  opts = {
    default_file_explorer = true,           -- netrw 대체
    skip_confirm_for_simple_edits = true,   -- 자잘한 편집 확인 생략
    view_options = { show_hidden = true },  -- 숨김 파일 표시

    keymaps = {
      ["<CR>"] = "actions.select",   -- Enter: 열기
      ["l"]     = "actions.select",   -- l: 들어가기
      ["h"]     = "actions.parent",   -- h: 상위로
      ["<BS>"]  = "actions.parent",   -- 백스페이스로 상위
      ["-"]     = "actions.parent",   -- - 유지
      ["q"]     = "actions.close",    -- q: 닫기
    },
  },

  keys = {
    { "-", "<cmd>Oil<cr>", desc = "Open parent directory (Oil)" },
    { "<leader>o", "<cmd>Oil<cr>", desc = "Open Oil file explorer" },
  },
}
