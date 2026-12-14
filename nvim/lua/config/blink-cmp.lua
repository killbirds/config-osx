---@module 'blink.cmp'
---@type blink.cmp.Config
return {
  -- 키 매핑
  -- blink의 "default" 프리셋은 <C-y> 확정이라 기존 손버릇과 달라지므로 preset = "none".
  keymap = {
    preset = "none",

    ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"] = { "hide", "fallback" },

    ["<C-d>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },

    -- 선택한 후보가 없으면 첫 항목을 확정한다.
    ["<CR>"] = { "select_and_accept", "fallback" },

    -- <Tab>: 메뉴가 떠 있으면 항목 순환, 스니펫 안이면 placeholder 이동, 나머지는 fallback
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },

    ["<C-n>"] = { "select_next", "fallback" },
    ["<C-p>"] = { "select_prev", "fallback" },
  },

  appearance = {
    -- Nerd Font Mono 기준 아이콘 정렬
    nerd_font_variant = "mono",
  },

  completion = {
    list = {
      selection = {
        preselect = false,
        auto_insert = false,
      },
    },

    menu = {
      border = "rounded",
      scrollbar = true,
      winhighlight = "Normal:Normal,FloatBorder:BlinkCmpMenuBorder,CursorLine:PmenuSel,Search:None",

      draw = {
        columns = {
          { "kind_icon", "kind" },
          { "label", "label_description", gap = 1 },
          { "source_name" },
        },
        components = {
          label = {
            width = { fill = true, max = 50 },
          },
          -- 소스 라벨을 기존 표기([LSP], [Snip] 등)와 같은 대괄호 형태로 감싼다
          source_name = {
            width = { max = 30 },
            text = function(ctx)
              return "[" .. ctx.source_name .. "]"
            end,
            highlight = "BlinkCmpSource",
          },
        },
      },
    },

    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
      window = {
        border = "rounded",
        max_width = 60,
        max_height = 15,
        winhighlight = "Normal:Normal,FloatBorder:BlinkCmpDocBorder,EndOfBuffer:Normal",
      },
    },

    ghost_text = { enabled = true },

    accept = {
      -- 괄호 자동 닫기는 nvim-autopairs가 담당한다.
      auto_brackets = { enabled = false },
    },
  },

  -- 시그니처 도움말은 0.11 내장 <C-s>를 계속 쓴다.
  -- blink 쪽을 쓰려면 enabled = true + keymap에 show_signature를 추가할 것.
  signature = { enabled = false },

  snippets = {
    -- 내장 vim.snippet 사용. friendly-snippets는 snippets 소스가 자동으로 읽는다.
    preset = "default",
  },

  sources = {
    -- 후보 순위는 배열 순서가 아니라 fuzzy 점수와 score_offset의 합으로 정한다.
    default = { "lsp", "path", "snippets", "buffer" },

    per_filetype = {
      lua = { "lazydev", inherit_defaults = true },
      gitcommit = { "buffer" },
    },

    providers = {
      lazydev = {
        name = "LazyDev",
        module = "lazydev.integrations.blink",
        score_offset = 100,
      },
      -- 같은 점수에서는 경로(기본 +3)보다 LSP 후보를 먼저 표시한다.
      lsp = { name = "LSP", score_offset = 4 },
      path = { name = "Path" },
      snippets = { name = "Snip" },
      cmdline = {
        name = "Cmd",
        min_keyword_length = 2,
      },
      buffer = {
        name = "Buf",
        min_keyword_length = function(ctx)
          return ctx.mode == "cmdline" and 2 or 3
        end,
        opts = {
          -- 화면 밖의 버퍼도 포함하되 로드된 작은 버퍼만 검색한다.
          get_bufnrs = function()
            local bufs = {}
            for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
              if vim.api.nvim_buf_is_loaded(bufnr) then
                local bufsize = vim.api.nvim_buf_get_offset(bufnr, vim.api.nvim_buf_line_count(bufnr))
                if bufsize < 1024 * 1024 then -- 1MB 미만 파일만
                  table.insert(bufs, bufnr)
                end
              end
            end
            return bufs
          end,
        },
      },
    },
  },

  cmdline = {
    keymap = { preset = "cmdline" },
    completion = {
      menu = { auto_show = true },
      ghost_text = { enabled = true },
    },
  },

  fuzzy = {
    -- cargo가 있으므로 소스 빌드된 Rust 매처를 쓴다.
    -- prebuilt 다운로드는 spec 쪽 build = "cargo build --release"로 대체했다.
    implementation = "prefer_rust_with_warning",
    prebuilt_binaries = { download = false },
    sorts = { "exact", "score", "sort_text" },
  },
}
