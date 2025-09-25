-- lua/plugins/cpp-runner.lua
-- C++: <leader>r 로 현재 .cpp 파일을 비동기로 빌드하고, input/<name>.txt가 있으면 < 리다이렉션해 실행.
-- - 빌드 진행/성공/실패를 notify로 표시
-- - 실패 시 g++ 출력은 Quickfix에 넣고 :copen
-- - out 디렉터리는 기본 "out". 필요 시 아래 OUT_DIR 변경.

return {
  "akinsho/toggleterm.nvim",

  -- 첫 사용 시 로드되도록 키 트리거만 등록 (스타트업 지연 없음)
  keys = {
    {
      "<leader>rc",
      function()
        -- ===== 설정 =====
        local OUT_DIR = "out"   -- 숨김 폴더
        local IN_DIR  = "input"  -- 입력 폴더
        local CXX     = "g++"    -- 컴파일러
        local CXXFLAGS = { "-std=c++20", "-O2" }

        -- ===== 의존/초기화 =====
        local ok, toggleterm = pcall(require, "toggleterm")
        if not ok then
          vim.notify("toggleterm not available", vim.log.levels.ERROR)
          return
        end

        -- setup은 1번만
        if not vim.g.__cpp_runner_toggleterm_setup then
          toggleterm.setup({
            start_in_insert = true,
            direction = "float",
            float_opts = { border = "rounded" },
          })
          vim.g.__cpp_runner_toggleterm_setup = true
        end
        local Terminal = require("toggleterm.terminal").Terminal

        -- ===== 유틸 =====
        local function proj_root()
          local f = vim.api.nvim_buf_get_name(0)
          if not f or f == "" then return vim.loop.cwd() end
          local file_dir = vim.fn.fnamemodify(f, ":h")
          local git = vim.fn.systemlist(
            "git -C " .. vim.fn.shellescape(file_dir) .. " rev-parse --show-toplevel"
          )[1]
          return (git and git ~= "") and git or file_dir
        end

        local function qf_set(title, text)
          local lines = type(text) == "table" and text
            or vim.split(tostring(text or ""), "\n", { plain = true })
          vim.fn.setqflist({}, " ", { title = title, lines = lines })
        end

        -- Neovim 0.10+: vim.system, 그 이하: jobstart 로 비동기 빌드
        local function build_async(src, out, on_done)
          local args = { CXX }
          vim.list_extend(args, CXXFLAGS)
          table.insert(args, src)
          table.insert(args, "-o")
          table.insert(args, out)

          local src_disp = vim.fn.fnamemodify(src, ":.")
          local out_disp = vim.fn.fnamemodify(out, ":.")
          vim.notify(("Building… %s → %s"):format(src_disp, out_disp))

          local t0 = vim.loop.hrtime()

          if type(vim.system) == "function" then
            return vim.system(args, { text = true }, function(obj)
              local dt = (vim.loop.hrtime() - t0) / 1e9
              if obj.code ~= 0 then
                qf_set("g++ build", obj.stderr ~= "" and obj.stderr or obj.stdout)
                vim.schedule(function()
                  vim.cmd("copen")
                  vim.notify(("Build failed (%.2fs)"):format(dt), vim.log.levels.ERROR)
                  if on_done then on_done(false) end
                end)
              else
                vim.schedule(function()
                  vim.notify(("Build success (%.2fs): %s"):format(dt, out_disp))
                  if on_done then on_done(true) end
                end)
              end
            end)
          else
            local stdout, stderr = {}, {}
            return vim.fn.jobstart(args, {
              stdout_buffered = true,
              stderr_buffered = true,
              on_stdout = function(_, data) if data then vim.list_extend(stdout, data) end end,
              on_stderr = function(_, data) if data then vim.list_extend(stderr, data) end end,
              on_exit = function(_, code)
                local dt = (vim.loop.hrtime() - t0) / 1e9
                if code ~= 0 then
                  qf_set("g++ build", (#stderr > 0 and stderr) or stdout)
                  vim.schedule(function()
                    vim.cmd("copen")
                    vim.notify(("Build failed (%.2fs)"):format(dt), vim.log.levels.ERROR)
                    if on_done then on_done(false) end
                  end)
                else
                  vim.schedule(function()
                    vim.notify(("Build success (%.2fs): %s"):format(dt, out_disp))
                    if on_done then on_done(true) end
                  end)
                end
              end,
            })
          end
        end

        -- ===== 메인 로직 =====
        local file = vim.api.nvim_buf_get_name(0)
        if not file or file == "" then
          return vim.notify("No file", vim.log.levels.WARN)
        end
        if not file:match("%.cpp$") then
          return vim.notify("Not a .cpp file", vim.log.levels.WARN)
        end
        if vim.bo.modified then vim.cmd.write() end

        local root = proj_root()
        local base = vim.fn.fnamemodify(file, ":t:r")

        local src_path = root .. "/src/" .. base .. ".cpp"
        if vim.fn.filereadable(src_path) == 0 then
          src_path = file -- src/<name>.cpp 없으면 현재 파일 사용
        end

        local out_dir = root .. "/" .. OUT_DIR
        local in_dir  = root .. "/" .. IN_DIR
        vim.fn.mkdir(out_dir, "p")
        vim.fn.mkdir(in_dir, "p")

        local out_path = out_dir .. "/" .. base .. ".out"
        local in_path  = in_dir  .. "/" .. base .. ".txt"

        build_async(src_path, out_path, function(ok)
          if not ok then return end
          local run_cmd = (vim.fn.filereadable(in_path) == 1)
            and (vim.fn.shellescape(out_path) .. " < " .. vim.fn.shellescape(in_path))
            or  (vim.fn.shellescape(out_path))

          local term = Terminal:new({
            cmd = run_cmd,
            dir = root,
            direction = "float",
            float_opts = { border = "rounded" },
            close_on_exit = false,
            hidden = true,
          })
          term:toggle()
        end)
      end,
      desc = "C++: build & run (async, float term)",
    },
  },
}
