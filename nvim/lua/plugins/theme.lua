return {
  -- Theme
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      -- LSP 진단 스타일은 integrations.native_lsp가 아니라 최상위 lsp_styles다.
      -- (integrations 아래에 두면 해당 integration 모듈이 없어 조용히 무시됨)
      lsp_styles = {
        underlines = {
          errors = { "undercurl" },
          hints = { "undercurl" },
          warnings = { "undercurl" },
          information = { "undercurl" },
        },
      },
      -- nvim-tree의 git 상태 색. catppuccin의 nvim-tree 통합은 Dirty·New·Deleted만 정하므로
      -- 여섯 가지를 팔레트 색으로 직접 정한다(변경=노랑, 스테이징=초록, 충돌=파랑, 이름 변경=주황,
      -- 새 파일=회색, 삭제=빨강 — 예전에 config/nvim-tree.lua가 Flat UI 색으로 주던 구분 그대로).
      -- nvim-tree는 이 옛 이름의 그룹이 있으면 새 이름(NvimTreeGit*Icon / *HL)을 여기에 링크한다.
      custom_highlights = function(colors)
        return {
          NvimTreeGitDirty = { fg = colors.yellow },
          NvimTreeGitStaged = { fg = colors.green },
          NvimTreeGitMerge = { fg = colors.blue },
          NvimTreeGitRenamed = { fg = colors.peach },
          NvimTreeGitNew = { fg = colors.overlay2 },
          NvimTreeGitDeleted = { fg = colors.red },
        }
      end,
      -- 자동 감지는 lazy 외에 쓰지 않는 vim.pack까지 매번 로드한다.
      -- 테마 연동이 필요한 플러그인을 추가할 때 이 목록도 갱신한다.
      auto_integrations = false,
      integrations = {
        blink_cmp = { enabled = true },
        fidget = true,
        fzf = true,
        gitsigns = true,
        illuminate = { enabled = true },
        indent_blankline = {
          enabled = true,
          scope_color = "lavender",
          colored_indent_levels = false,
        },
        lsp_trouble = true,
        mason = true,
        mini = { enabled = true },
        nvimtree = true,
        which_key = true,
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd([[colorscheme catppuccin]])
    end,
  },
}
