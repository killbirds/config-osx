return {
  -- 자동완성 & LSP
  {
    "saghen/blink.cmp",
    -- v2(main)는 breaking change가 진행 중이고 blink.lib 의존이 추가되므로 v1에 고정한다.
    version = "1.*",
    -- prebuilt 바이너리를 GitHub에서 내려받는 대신 로컬 cargo로 빌드한다.
    -- (사내망에서 release 다운로드가 막혀도 동작하고, 결과가 결정적이다)
    build = "cargo build --release",
    dependencies = { "rafamadriz/friendly-snippets" },
    -- 파일을 열면 config/lsp-capabilities.lua가 클라이언트 시작 전에 blink을 불러온다.
    -- 빈 화면에서는 실제 입력을 시작할 때까지 로드를 미룬다.
    event = { "InsertEnter", "CmdlineEnter" },
    opts = function()
      return require("config.blink-cmp")
    end,
  },
  -- Neovim 설정/플러그인 Lua 편집용 lua_ls 자동 구성
  -- 열린 파일의 require()를 감지해 해당 플러그인 경로만 lua_ls workspace에
  -- 지연 추가한다 (전체 플러그인 인덱싱 없이 vim.* / 플러그인 API 자동완성 제공)
  {
    "folke/lazydev.nvim",
    ft = "lua", -- lua 파일에서만 로드
    opts = {
      library = {
        -- vim.uv를 사용하는 파일에서 luv 타입 정의 로드
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "LspCleanup", "LspStatus", "LspRestart" },
    keys = {
      {
        "<leader>th",
        function()
          local bufnr = vim.api.nvim_get_current_buf()
          local filter = { bufnr = bufnr }
          local enabled = vim.lsp.inlay_hint.is_enabled(filter)
          vim.lsp.inlay_hint.enable(not enabled, filter)
        end,
        desc = "Toggle Inlay Hints",
      },
    },
    config = function()
      require("config.nvim-lspconfig")
    end,
  },
  {
    "scalameta/nvim-metals",
    ft = { "scala", "sbt", "java" },
    cmd = { "MetalsStart" },
    config = function()
      require("config.nvim-metals")
    end,
  },

  -- Mason
  {
    "mason-org/mason.nvim",
    -- 아래 mason-lspconfig가 첫 파일을 연 뒤 dependency로 끌어올린다.
    -- 바이너리 PATH는 lua/init.lua가 미리 넣으므로 그 전에도 서버/도구는 실행된다.
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll", "MasonLog", "MasonUpdate" },
    config = function()
      require("config.mason")
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    -- 파일 열기 경로에서 뺀다(mason registry 로드 ~10ms). 서버 시작은 nvim-lspconfig가
    -- 하고, 여기서는 ensure_installed와 설치 후 재시작 훅만 담당하므로 늦어도 된다.
    -- VeryLazy를 쓰면 안 된다: 파일 없이 띄워도 발생해서 dependencies의 nvim-lspconfig와
    -- 그것이 require하는 blink.cmp까지 매번 로드된다. 첫 파일을 연 뒤 조금 늦게 로드한다.
    lazy = true,
    cmd = { "LspInstall", "LspUninstall" },
    init = function()
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
        once = true,
        callback = function()
          vim.defer_fn(function()
            require("lazy").load({ plugins = { "mason-lspconfig.nvim" } })
          end, 100)
        end,
      })
    end,
    config = function()
      require("config.mason-lspconfig")
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    cmd = {
      "MasonToolsInstall",
      "MasonToolsInstallSync",
      "MasonToolsUpdate",
      "MasonToolsUpdateSync",
      "MasonToolsClean",
    },
    config = function()
      require("config.mason-tool-installer")
    end,
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("config.nvim-treesitter")
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    lazy = false,
    config = function()
      require("config.nvim-treesitter-textobjects").setup()
    end,
  },

  -- LSP 진행 상태 표시
  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    opts = {
      progress = {
        poll_rate = 0,
        suppress_on_insert = true,
        ignore_done_already = true,
        ignore_empty_message = true,
        display = {
          render_limit = 5,
          done_ttl = 2,
          done_icon = "✓",
          done_style = "Constant",
          progress_icon = { "dots_bounce", rate = 0.5 },
          progress_style = "WarningMsg",
          group_style = "Title",
          icon_style = "Question",
          priority = 40,
          skip_history = true,
        },
      },
      notification = {
        poll_rate = 10,
        filter = vim.log.levels.WARN,
        override_vim_notify = false,
        window = {
          winblend = 0,
          border = "rounded",
          zindex = 45,
          max_width = 0,
          max_height = 0,
          x_padding = 1,
          y_padding = 0,
          align = "bottom",
          relative = "editor",
          avoid = { "NvimTree" },
        },
      },
      logger = {
        level = vim.log.levels.WARN,
        float_precision = 0.01,
        path = string.format("%s/fidget.nvim.log", vim.fn.stdpath("cache")),
      },
    },
  },

  -- 린트 및 포맷팅
  {
    "stevearc/conform.nvim",
    -- 첫 저장 때 lazy.nvim이 새로 등록된 포매팅 autocmd에도 BufWritePre를 전달한다.
    event = "BufWritePre",
    cmd = { "ConformInfo", "Format" },
    keys = {
      {
        "<leader>fmt",
        function()
          -- :Format과 같은 포매터 정책을 적용한다. Java는 LSP 포맷을 쓰지 않는다.
          require("config.conform").format_buffer()
        end,
        mode = "n",
        desc = "Format buffer",
      },
      {
        "<leader>fmt",
        function()
          -- 마지막 행까지 포함한 범위는 config/conform.lua에서 계산한다.
          require("config.conform").format_visual()
        end,
        mode = "x", -- "v"는 select 모드(스니펫 placeholder)에도 걸린다
        desc = "Format selected lines",
      },
    },
    config = function()
      require("config.conform")
    end,
  },
}
