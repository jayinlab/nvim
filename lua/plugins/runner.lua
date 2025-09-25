
-- lua/plugins/runner.lua
return {
  {
    -- 원격 리포 아님! 로컬 디렉토리를 가리켜서 fetch를 막습니다.
    name = "runner-dispatcher",
    dir = vim.fn.stdpath("config"),
    event = "VeryLazy",
    config = function()
      local function press(lhs)
        local keys = vim.api.nvim_replace_termcodes(lhs, true, false, true)
        -- "m" = mapping으로 처리되도록 (lazy 키핸들러가 가로채서 로드)
        vim.api.nvim_feedkeys(keys, "m", false)
      end

      local function dispatch_run()
        local ft = vim.bo.filetype
        if ft == "python" then
          press("<leader>rp")
        elseif ft == "c" or ft == "cpp" or ft == "cxx" then
          press("<leader>rc")
        else
          vim.notify(("No runner for filetype: %s"):format(ft), vim.log.levels.WARN)
        end
      end

      -- 기본: 현재 파일 실행(자동 감지)
      vim.keymap.set("n", "<leader>r", dispatch_run,
        { silent = true, desc = "Run current file (dispatch)" })
    end,
  },
}
