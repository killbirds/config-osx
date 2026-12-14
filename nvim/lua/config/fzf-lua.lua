-- "telescope"는 fzf-lua 내장 프로필이다. 키와 액션 테이블의 첫 항목 true는 기본값을 유지한다.
local fzf = require("fzf-lua")
local fzf_actions = require("fzf-lua.actions")

-- <C-t>로 검색 결과를 Trouble에 넘긴다.
local trouble_open = nil
do
  local ok, trouble_fzf = pcall(require, "trouble.sources.fzf")
  if ok and trouble_fzf.actions then
    trouble_open = trouble_fzf.actions.open
  end
end

-- 각 검색창의 최근 쿼리 100개를 저장한다. Ctrl-N/P로 이동한다.
local history_dir = vim.fn.stdpath("state") .. "/fzf-lua-history"
vim.fn.mkdir(history_dir, "p")

---@param name string picker 이름 (히스토리 파일명으로 쓰인다)
local function history(name)
  return {
    ["--history"] = history_dir .. "/" .. name,
    ["--history-size"] = 100,
  }
end

fzf.setup({
  "telescope", -- 베이스 프로필

  -- 항목 선택 창은 미리보기 없이 표시한다.
  ui_select = function(ui_opts, items)
    return vim.tbl_deep_extend("force", ui_opts or {}, {
      winopts = {
        width = 0.8,
        -- 항목 수에 맞춰 높이를 줄여 dropdown처럼 보이게 한다
        height = math.min(#items + 4, math.floor(vim.o.lines * 0.8)),
        preview = { hidden = true },
      },
    })
  end,

  winopts = {
    -- fzf 터미널에서는 전역 창 이동 키를 덮어써서 Ctrl-J/K로 항목을 선택한다.
    on_create = function(e)
      for _, key in ipairs({ "<C-j>", "<C-k>" }) do
        vim.keymap.set("t", key, key, { buf = e.bufnr, nowait = true })
      end
    end,
  },

  keymap = {
    builtin = {
      true, -- 프로필/기본 키맵 상속 (F1~F9, <C-d>/<C-u> preview 스크롤 등)
      ["<C-h>"] = "toggle-help",
    },
    fzf = {
      true, -- 기본 fzf 바인딩 상속
    },
  },

  actions = {
    files = {
      true, -- 기본 파일 액션 상속 (enter, ctrl-s/v, alt-q, alt-i/h/f 등)
      ["ctrl-o"] = fzf_actions.file_edit_or_qf,
      -- trouble의 액션은 { fn = ..., prefix = ..., desc = ... } table인데
      -- fzf-lua의 주석은 fun(...)만 허용해 타입 경고가 난다. fzf-lua는 실제로
      -- action table을 받으므로(동작 확인됨) 경고만 억제한다.
      ---@diagnostic disable-next-line: assign-type-mismatch
      ["ctrl-t"] = trouble_open,
    },
  },

  -- 주의: fzf-lua의 file_ignore_patterns도 Lua 패턴이므로 .은 %.로 이스케이프한다
  -- (기존 설정에 남아 있던 주석과 같은 이유다).
  defaults = {
    file_ignore_patterns = { "node_modules/", "%.git/", "yarn%.lock", "%.cache/" },
  },

  files = {
    fzf_opts = history("files"),
  },

  grep = {
    fzf_opts = history("grep"),
    -- rg는 이미 .gitignore를 존중한다. hidden 파일은 alt-h로 토글.
  },

  buffers = {
    fzf_opts = history("buffers"),
    sort_lastused = true,
    ignore_current_buffer = true,
  },

  helptags = {
    fzf_opts = history("helptags"),
  },
})
