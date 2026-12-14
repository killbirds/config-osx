local herdr = require("config.herdr")
if herdr.launched_by_mod() then
  return -- Herdr의 파일 미리보기 pane은 탭 바를 숨긴다.
end

local bento = require("bento")
local api = require("bento.api")

-- Bento는 표시 이름을 그대로 tabline 형식 문자열에 넣는다.
-- 파일명에 포함된 %가 서식 지정자로 해석되지 않도록 한다.
local utils = require("bento.utils")
local display_names = utils.get_display_names
---@diagnostic disable-next-line: duplicate-set-field
utils.get_display_names = function(paths)
  local names = display_names(paths)
  for path, name in pairs(names) do
    names[path] = name:gsub("%%", "%%%%")
  end
  return names
end

local function paint()
  local colors = require("catppuccin.palettes").get_palette()
  local bar_bg = herdr.background() or colors.mantle
  vim.api.nvim_set_hl(0, "BentoBar", { bg = bar_bg })
  vim.api.nvim_set_hl(0, "BentoCurrent", { fg = colors.lavender, bold = true })
  -- 탐색기 위 칸은 탭 바와 같은 바탕에 제목만 쓰고, 탐색기의 세로 구분선을 탭 바 줄까지 잇는다.
  local separator = vim.api.nvim_get_hl(0, { name = "NvimTreeWinSeparator", link = false })
  vim.api.nvim_set_hl(0, "BentoSidebar", { fg = colors.blue, bg = bar_bg, bold = true })
  vim.api.nvim_set_hl(0, "BentoSidebarSeparator", { fg = separator.fg, bg = bar_bg })
  api.refresh_menu()
end

bento.setup({
  ui = { mode = "tabline" },
  highlights = {
    window_bg = "BentoBar",
    current = "BentoCurrent",
    label_minimal = "Comment",
    label = "DiagnosticHint",
    separator = "NonText",
  },
})

-- 라벨에서 뺄 글자는 bento.ui가 로드되기 전에 정해야 한다. bento.ui는 처음 로드될 때 라벨 후보 표
-- (bento.line_keys)를 잡아 두고, register_* 함수는 그 표를 새 표로 바꿀 뿐이다(bento/ui.lua:7,
-- bento/api.lua). ui가 먼저 로드되면 D·L이 버퍼 라벨로도 붙어서, 탭 바에 보이는 D를 누르면 그 버퍼로
-- 가지 않고 삭제 모드가 된다(실측). 그래서 액션 등록을 paint()와 register_*_key보다 앞에 둔다.
-- K도 뺀다. LSP가 붙은 버퍼의 K(hover)는 버퍼 로컬이라 전역에 거는 라벨 매핑보다 앞선다(실측).
bento.line_keys = vim.tbl_filter(function(key)
  return key ~= "K"
end, bento.line_keys)

-- 버퍼 번호로 연다. 내장 open은 저장해 둔 이름을 bufnr()로 다시 찾는데, bufnr()는 이름을 패턴으로
-- 읽어서 `[id].tsx`를 고르면 `i.tsx`가 열리고, :file로 이름을 바꾼 버퍼는 옛 경로를 연다(실측).
api.register_action("open", {
  key = "<CR>",
  action = function(buf)
    vim.cmd.buffer(buf)
    api.collapse_menu()
  end,
})
api.register_action("lock", { key = "L", action = api.actions.lock })
api.register_action("delete", {
  key = "D",
  hl = "DiagnosticError",
  action = function(buf)
    -- 기존 저장 확인과 창 배치를 유지한다.
    api.collapse_menu()
    vim.cmd("Bdelete " .. buf)
  end,
})
api.set_default_action("open")

-- 왼쪽 탐색기 위에는 버퍼 탭을 그리지 않는다(예전 bufferline의 offsets와 같은 모양).
-- Bento는 오프셋 설정이 없다. 화면 너비(nvim_list_uis)로 페이지를 나눈 뒤 완성된 문자열을
-- vim.o.tabline에 넣을 뿐이다. 그래서 bento.ui 모듈 하나만 직접 불러, 그 모듈이 보는 vim에서만
-- 화면 너비를 사이드바만큼 줄이고 tabline 앞에 사이드바 자리를 붙인다. 전역 vim·vim.api는 그대로다.
local sidebar_filetypes = { NvimTree = true }

-- 현재 탭 맨 왼쪽 사이드바의 너비(세로 구분선 포함). 없으면 0.
local function sidebar_width()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if
      sidebar_filetypes[vim.bo[vim.api.nvim_win_get_buf(win)].filetype]
      and vim.api.nvim_win_get_config(win).relative == ""
      and vim.api.nvim_win_get_position(win)[2] == 0
    then
      local width = vim.api.nvim_win_get_width(win)
      return width < vim.o.columns and width + 1 or 0
    end
  end
  return 0
end

do
  local path = vim.api.nvim_get_runtime_file("lua/bento/ui.lua", false)[1]
  local chunk = path and package.loaded["bento.ui"] == nil and loadfile(path)
  if chunk then
    local api_view = setmetatable({
      nvim_list_uis = function()
        local uis = vim.api.nvim_list_uis()
        if uis[1] then
          uis[1].width = uis[1].width - sidebar_width()
        end
        return uis
      end,
    }, { __index = vim.api })
    local o_view = setmetatable({}, {
      __index = function(_, name)
        return vim.o[name]
      end,
      __newindex = function(_, name, value)
        local width = name == "tabline" and value ~= "" and sidebar_width() or 0
        if width > 0 then
          local tree_width = width - 1
          local title = (" File Explorer"):sub(1, tree_width)
          value = ("%%#BentoSidebar#%s%s%%#BentoSidebarSeparator#%s"):format(
            title,
            (" "):rep(tree_width - #title),
            vim.o.fillchars:match("vert:([^,]+)") or "│"
          ) .. value
        end
        vim.o[name] = value
      end,
    })
    local vim_view = setmetatable({ api = api_view, o = o_view }, { __index = vim })
    setfenv(chunk, setmetatable({ vim = vim_view }, { __index = getfenv(1) }))
    package.loaded["bento.ui"] = chunk("bento.ui")
  end
end

-- 여기서부터 bento.ui가 로드된다.
-- 페이지 키는 다른 매핑의 접두어가 아니어야 한다. `[`·`]`는 `]m`, `]c`, `]]` 등과 겹쳐서 누른 뒤
-- timeoutlen만큼 기다리고, 그 안에 친 라벨 글자는 `]m` 같은 이동으로 실행된다.
api.register_collapse_key("<Esc>")
api.register_prev_page_key("<Left>")
api.register_next_page_key("<Right>")

paint()
local group = vim.api.nvim_create_augroup("BentoTheme", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = paint })
vim.api.nvim_create_autocmd("User", { group = group, pattern = "HerdrThemeChanged", callback = paint })

local function in_file_window()
  local buf = vim.api.nvim_get_current_buf()
  return vim.fn.win_gettype() == "" and utils.buffer_is_valid(buf, vim.api.nvim_buf_get_name(buf))
end

local function tabline_visible()
  return vim.o.tabline ~= ""
end

-- Bento는 setup 100ms 뒤에 탭 바를 한 번 켠다(bento/init.lua의 setup). 그때 보여 줄 버퍼가 없으면
-- (Bento를 불러온 첫 파일을 곧바로 닫으면) 켜지 않고 끝나므로, 그 시도가 지난 뒤로는 이쪽이 연다.
local started = false
vim.defer_fn(function()
  started = true
  if not tabline_visible() and in_file_window() then
    api.toggle_menu()
  end
end, 150)

-- Bento는 BufEnter에서 탭 바를 먼저 그리고 나서 접근 시각을 기록한다. 최근 접근순이라 방금 들어온
-- 버퍼가 커서를 움직일 때까지 옛 자리에 남고, <Space>bb로 펼치는 순간 순서와 라벨이 바뀌어 보고 누른
-- 글자가 다른 버퍼를 고른다(실측). 그 뒤에 다시 그린다.
-- 수정 색도 Bento는 커서를 움직일 때에야 고쳐서 `:wall` 뒤에도 남는다(실측). 저장할 때 다시 그린다.
-- (수정 색은 현재 버퍼가 아닌 탭에만 보이므로 편집 중에는 다시 그릴 일이 없다.)
-- BufDelete 도중에는 삭제 대상이 여전히 listed 상태일 수 있어 역시 미룬다.
vim.api.nvim_create_autocmd({ "BufEnter", "BufDelete", "BufWritePost" }, {
  group = group,
  callback = vim.schedule_wrap(api.refresh_menu),
})

-- 탐색기를 열고 닫거나 너비를 바꾸면 탭 바의 사이드바 자리도 다시 잰다. 포커스가 그대로인
-- 채로(:NvimTreeClose 등) 창만 바뀌면 BufEnter가 오지 않는다.
vim.api.nvim_create_autocmd({ "WinNew", "WinClosed", "WinResized" }, {
  group = group,
  callback = vim.schedule_wrap(api.refresh_menu),
})

-- Bento는 목록에 있는 버퍼의 이름을 다시 읽지 않는다. :file이나 :saveas로 바꾼 이름을 반영한다.
vim.api.nvim_create_autocmd("BufFilePost", {
  group = group,
  callback = function(ev)
    for _, mark in ipairs(bento.marks) do
      if mark.buf_id == ev.buf then
        mark.filename = utils.get_buffer_name(ev.buf)
      end
    end
    vim.schedule(api.refresh_menu)
  end,
})

local selecting = false
vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
  group = group,
  callback = function()
    -- Bento는 선택 키를 전역에 등록한다. 다른 창의 로컬 키와 섞이지 않게 한다.
    if selecting then
      selecting = false
      api.collapse_menu()
    end
  end,
})

-- 첫 표시는 Bento가 맡는다. 마지막 파일을 닫은 뒤에만 직접 다시 연다.
vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost", "BufWritePost" }, {
  group = group,
  callback = function()
    if started and not tabline_visible() and in_file_window() then
      api.toggle_menu()
    end
  end,
})

vim.keymap.set("n", "<leader>bb", function()
  if not in_file_window() then
    vim.notify("파일 편집 창에서 버퍼를 선택하세요.", vim.log.levels.INFO)
    return
  end
  -- 첫 입력이 초기 렌더링보다 빠르면 뒤따르는 글자가 일반 명령으로 실행되지 않게 기다린다.
  local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
  if not tabline_visible() then
    if started then
      api.toggle_menu()
    elseif not vim.wait(500, tabline_visible, 5) then
      return
    end
  end
  if win == vim.api.nvim_get_current_win() and buf == vim.api.nvim_get_current_buf() and in_file_window() then
    selecting = true
    api.expand_menu()
  end
end, { desc = "Select buffer by label" })
