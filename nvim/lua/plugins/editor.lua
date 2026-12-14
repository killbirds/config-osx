return {
  -- 주석은 내장 gc/gcc와 Treesitter의 commentstring을 사용한다.
  -- 기존 텍스트를 감싸거나 바꿀 때만 로드한다. 기본 s/S는 그대로 둔다.
  {
    "nvim-mini/mini.surround",
    version = "*",
    main = "mini.surround",
    keys = {
      { "<leader>sa", mode = { "n", "x" }, desc = "Add surrounding" },
      { "<leader>sd", desc = "Delete surrounding" },
      { "<leader>sr", desc = "Replace surrounding" },
    },
    opts = {
      mappings = {
        add = "<leader>sa",
        delete = "<leader>sd",
        replace = "<leader>sr",
        find = "",
        find_left = "",
        highlight = "",
        suffix_last = "",
        suffix_next = "",
      },
    },
  },

  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    event = "VeryLazy",
    config = function()
      require("config.multicursor").setup()
    end,
  },

  -- 자동 괄호 닫기
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = true, -- treesitter 통합
      disable_filetype = { "fzf", "fff_input" },
      fast_wrap = {
        map = "<M-e>",
        chars = { "{", "[", "(", '"', "'" },
        pattern = [=[[%'%"%>%]%)%}%,]]=],
        end_key = "$",
        keys = "qwertyuiopzxcvbnmasdfghjkl",
        check_comma = true,
        highlight = "Search",
        highlight_grey = "Comment",
      },
    },
  },

  -- 하이라이트된 단어 모두 표시
  {
    "RRethy/vim-illuminate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("illuminate").configure({
        -- "treesitter" provider는 쓰지 않는다. nvim-treesitter.locals를 require하는데
        -- 우리가 쓰는 nvim-treesitter main 브랜치에는 그 모듈이 없어 항상 빈 결과였다
        -- (illuminate/providers/treesitter.lua의 pcall(require, ...) 실패).
        providers = { "lsp", "regex" },
        delay = 200,
        filetypes_denylist = {
          "NvimTree",
          "fzf",
          "fff_input",
          "fff_list",
          "fff_preview",
          "lazy",
          "mason",
          "help",
        },
        -- 큰 파일에서는 정규식 검색을 생략한다.
        large_file_cutoff = 2000,
        large_file_overrides = {
          providers = { "lsp" },
        },
      })
    end,
  },
}
