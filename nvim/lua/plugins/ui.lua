return {
  -- Statusline & UI
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",
    event = "VeryLazy",
    config = function()
      require("config.lualine")
    end,
  },
  {
    "serhez/bento.nvim",
    lazy = true,
    init = function()
      -- :file과 첫 :write도 감지한다. FFF 같은 임시 버퍼의 이름 변경은 건너뛴다.
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "BufFilePost", "BufWritePost" }, {
        callback = function(ev)
          local bo = vim.bo[ev.buf]
          if bo.buflisted and bo.buftype == "" and vim.api.nvim_buf_get_name(ev.buf) ~= "" then
            require("lazy").load({ plugins = { "bento.nvim" } })
            return true
          end
        end,
      })
    end,
    config = function()
      require("config.bento")
    end,
  },
  {
    -- bufdelete.nvim(archive됨, 마지막 커밋 2024-02)을 대체한다. 창 배치를 유지한 채 버퍼를 지운다.
    "nvim-mini/mini.bufremove",
    version = "*",
    cmd = { "Bdelete", "Bwipeout" },
    keys = {
      {
        "<C-c>",
        function()
          require("config.bufdelete").smart_bufdelete()
        end,
        silent = true,
        desc = "Delete current buffer unless it is protected",
      },
    },
    config = function()
      require("config.bufdelete").setup()
    end,
  },

  -- 인덴트 가이드
  {
    "lukas-reineke/indent-blankline.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local hooks = require("ibl.hooks")
      -- 대용량 버퍼 등에서 끈 Treesitter를 범위 표시 때문에 다시 돌리지 않는다.
      hooks.register(hooks.type.SCOPE_ACTIVE, function(buf)
        return vim.b[buf].ts_highlight == true
      end)

      -- FileType 도중 line("w$")를 조회하면 Markdown의 conceal 처리가 동기 파싱을
      -- 유발한다. +IBLToggle이 첫 호출부터 동작하도록 초기화는 하고 그리기만 미룬다.
      local ibl = require("ibl")
      local ready = false
      hooks.register(hooks.type.ACTIVE, function()
        return ready
      end)
      ibl.setup()
      vim.schedule(function()
        ready = true
        ibl.refresh_all()
      end)
    end,
  },

  -- Trouble.nvim for diagnostics, references, etc.
  {
    "folke/trouble.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",
    cmd = { "Trouble" },
    config = function()
      require("config.trouble")
    end,
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "진단 목록 표시" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "현재 버퍼 진단 목록" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "로케이션 리스트" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "퀵픽스 리스트" },
      { "<leader>xl", "<cmd>Trouble lsp toggle<cr>", desc = "LSP 참조/정의/구현" },
      { "<leader>xs", "<cmd>Trouble symbols toggle<cr>", desc = "문서 심볼" },
    },
  },
}
