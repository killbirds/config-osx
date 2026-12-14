return {
  -- File Explorer
  {
    "nvim-tree/nvim-tree.lua",
    cmd = {
      "NvimTreeOpen",
      "NvimTreeClose",
      "NvimTreeToggle",
      "NvimTreeFocus",
      "NvimTreeRefresh",
      "NvimTreeClipboard",
      "NvimTreeFindFile",
      "NvimTreeFindFileToggle",
      "NvimTreeResize",
      "NvimTreeCollapse",
      "NvimTreeCollapseKeepBuffers",
      "NvimTreeHiTest",
    },
    keys = {
      { "<F2>", "<cmd>NvimTreeToggle<CR>", desc = "toggle nvim-tree" },
      {
        "<F3>",
        function()
          require("nvim-tree.api").tree.find_file({ open = true, focus = true })
        end,
        desc = "find_file nvim-tree",
      },
      {
        "<leader>tr",
        function()
          require("nvim-tree.api").tree.reload()
        end,
        desc = "Reload nvim-tree",
      },
      {
        "<leader>tf",
        function()
          local tree = require("nvim-tree.api").tree
          if tree.is_visible() then
            tree.focus()
          else
            tree.open({ find_file = true })
          end
        end,
        desc = "Focus or Open nvim-tree with current file",
      },
    },
    dependencies = "nvim-tree/nvim-web-devicons",
    init = function()
      local group = vim.api.nvim_create_augroup("NvimTreeStartup", { clear = true })

      vim.api.nvim_create_autocmd("VimEnter", {
        group = group,
        callback = function(data)
          if data.file ~= "" and vim.fn.isdirectory(data.file) == 1 then
            vim.cmd.cd(data.file)
            vim.schedule(function()
              vim.cmd("NvimTreeOpen")
            end)
            return
          end

          -- `nvim -O a.txt 디렉토리`처럼 디렉토리를 현재 창이 아닌 창에 열면, 그 창은 포커스를
          -- 받기 전까지 빈 버퍼로 보였다(실측). nvim-tree는 현재 창의 버퍼만 차지하므로
          -- 그 창에 한 번 들어갔다 나온다. 들어갈 때의 BufEnter를 아래 autocmd가 받아 nvim-tree를
          -- 부른다. 이 콜백 안(nested 아님)에서는 BufEnter가 나지 않아 schedule로 미룬다.
          local cur = vim.api.nvim_get_current_win()
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            local name = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win))
            if win ~= cur and name ~= "" and vim.fn.isdirectory(name) == 1 then
              vim.schedule(function()
                if not vim.api.nvim_win_is_valid(win) then
                  return
                end
                vim.api.nvim_set_current_win(win)
                if vim.api.nvim_win_is_valid(cur) then
                  vim.api.nvim_set_current_win(cur)
                end
              end)
              return -- nvim-tree는 탭마다 트리 하나다. 디렉토리 창이 더 있으면 포커스 때 맡는다.
            end
          end
        end,
      })

      -- 시작한 뒤 nvim-tree가 아직 안 올라온 상태에서 디렉토리에 들어가면(`:e 디렉토리`,
      -- 디렉토리 경로 위 gf) 맡을 것이 없어 빈 버퍼가 된다. netrw와 0.13 plugin/dir.lua를
      -- 꺼 두었기 때문이다(lua/init.lua). 그때 nvim-tree를 불러 같은 버퍼에 BufEnter를 다시
      -- 보내, 이미 올라와 있을 때와 같이 nvim-tree의 hijack_directories가 맡게 한다.
      -- 시작 인자로 준 디렉토리는 위 VimEnter가 맡으므로 VimEnter 전에는 건드리지 않는다.
      vim.api.nvim_create_autocmd("BufEnter", {
        group = group,
        nested = true,
        callback = function(data)
          -- true를 돌려주면 이 autocmd는 지워진다: nvim-tree가 올라온 뒤로는 그쪽이 맡는다.
          if package.loaded["nvim-tree"] then
            return true
          end
          if vim.v.vim_did_enter == 0 or vim.fn.isdirectory(vim.api.nvim_buf_get_name(data.buf)) == 0 then
            return
          end
          require("lazy").load({ plugins = { "nvim-tree.lua" } })
          vim.api.nvim_exec_autocmds("BufEnter", { group = "NvimTree", buf = data.buf })
          return true
        end,
      })
    end,
    config = function()
      require("config.nvim-tree")
    end,
  },

  -- 첫 검색까지 Rust 인덱스 초기화를 미룬다.
  {
    "dmtrKovalenko/fff",
    version = "v0.11.0",
    build = "cargo +stable build --release --locked -p fff-nvim",
    cmd = { "FFFFind", "FFFResume", "FFFScan", "FFFRefreshGit", "FFFClearCache", "FFFHealth", "FFFDebug", "FFFOpenLog" },
    keys = {
      { "<C-p>", "<cmd>FFFFind<cr>", desc = "Find files (FFF)" },
      { "<leader>ff", "<cmd>FFFFind<cr>", desc = "Find files (FFF)" },
      {
        "<leader>fg",
        function()
          require("fff").live_grep()
        end,
        desc = "Live grep (FFF)",
      },
      { "<leader>fT", "<cmd>FFFResume<cr>", desc = "Resume FFF" },
    },
    opts = {
      lazy_sync = true,
      keymaps = {
        move_up = { "<Up>", "<C-p>", "<C-k>" },
        move_down = { "<Down>", "<C-n>", "<C-j>" },
      },
    },
  },

  -- fzf-lua는 Trouble 연동과 Git, LSP, 키맵 등 나머지 검색을 담당한다.
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<leader>fF", "<cmd>FzfLua files<cr>", desc = "Find files (fzf-lua)" },
      { "<leader>fG", "<cmd>FzfLua live_grep<cr>", desc = "Live grep (fzf-lua)" },
      { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Find buffers" },
      { "<leader>fk", "<cmd>FzfLua keymaps<cr>", desc = "Find keymaps" },
      { "<leader>fj", "<cmd>FzfLua jumps<cr>", desc = "Jump list" },
      { "<leader>fc", "<cmd>FzfLua git_bcommits<cr>", desc = "Git commits for current file" },
      { "<leader>fh", "<cmd>FzfLua helptags<cr>", desc = "Help tags" },
      { ",ag", "<cmd>FzfLua live_grep<cr>", desc = "Live grep" },
      { "<leader>fr", "<cmd>FzfLua resume<cr>", desc = "Resume fzf-lua" },
      { "<leader>fP", "<cmd>FzfLua builtin<cr>", desc = "FzfLua pickers" },
      -- 바뀐 파일 목록(diff 미리보기). 에이전트가 고친 파일을 훑을 때 쓴다.
      { "<leader>fs", "<cmd>FzfLua git_status<cr>", desc = "Git status (changed files)" },
      {
        "<leader>fo",
        function()
          -- 이 프로젝트(cwd)에서 연 파일만, 이번 세션에 연 것도 포함해서 보여 준다.
          require("fzf-lua").oldfiles({ cwd_only = true, include_current_session = true })
        end,
        desc = "Recent files (cwd)",
      },
      -- 내장 grr은 quickfix로 보낸다. 이쪽은 참조가 여럿이면 미리보기를 보면서 고르고,
      -- 하나뿐이면 바로 그리로 간다(fzf-lua lsp.jump1 기본값).
      -- (<leader>fr은 resume이라 대문자를 쓴다)
      { "<leader>fR", "<cmd>FzfLua lsp_references<cr>", desc = "LSP references" },
      {
        "<leader>ag",
        function()
          -- 커서 아래 단어로 시작하고 쿼리를 수정할 때마다 rg를 다시 실행한다.
          require("fzf-lua").live_grep({ search = vim.fn.expand("<cword>") })
        end,
        desc = "Live grep word under cursor",
      },
    },
    config = function()
      require("config.fzf-lua")
    end,
  },
}
