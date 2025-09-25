return {
  -- 1) Telescope 쪽에서 projects 익스텐션을 로드
  {
    "nvim-telescope/telescope.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.extensions = opts.extensions or {}
      opts.extensions.projects = opts.extensions.projects or {} -- 옵션 없으면 빈 테이블이면 됨
      -- Telescope가 설정되고 나서 익스텐션 로드
      require("telescope").load_extension("projects")
      return opts
    end,
    -- 키맵도 Telescope 쪽에 두면 의존성/로드 순서가 깔끔
    keys = {
      { "<leader>p", "<cmd>Telescope projects<cr>", desc = "Projects" },
    },
  },

  -- 2) project.nvim 자체 설정
  {
    "ahmedkhalf/project.nvim",
    event = "VeryLazy", -- 느긋하게 로드해도 Telescope에서 익스텐션 이미 로드함
    opts = {
      detection_methods = { "lsp", "pattern" },
      patterns = { ".git", "Makefile", "package.json", "CMakeLists.txt", "pyproject.toml" },
      manual_mode = false,
      -- scope = "tab",
      -- silent_chdir = true,
    },
    config = function(_, opts)
      require("project_nvim").setup(opts)
      -- 여기서 load_extension 다시 부를 필요 없음 (위에서 이미 처리)
    end,
  },
}
