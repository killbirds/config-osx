-- 사인 색은 plugins/theme.lua에서 켠 catppuccin의 gitsigns 통합이 정한다.
-- 예전에는 Flat UI 색을 하드코딩하고 ColorScheme마다 다시 덮어써서 테마와 따로 놀았다.

require("gitsigns").setup({
  signs = {
    add = { text = "│" },
    change = { text = "│" },
    delete = { text = "_" },
    topdelete = { text = "‾" },
    changedelete = { text = "~" },
    untracked = { text = "┆" },
  },
  attach_to_untracked = true, -- 추적되지 않는 파일에도 연결 (개선)
  current_line_blame_opts = {
    delay = 500, -- 500ms 지연 후 표시
    ignore_whitespace = true, -- 공백 변경 무시
  },
  current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
  max_file_length = 40000, -- 처리할 최대 파일 길이 제한
  preview_config = {
    border = "rounded",
    style = "minimal",
    relative = "cursor",
    row = 0,
    col = 1,
  },
  -- Git 작업 관련 설정 추가
  on_attach = function(bufnr)
    local gs = package.loaded.gitsigns

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buf = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    map("n", "]c", function()
      if vim.wo.diff then
        return "]c"
      end
      vim.schedule(function()
        gs.nav_hunk("next")
      end)
      return "<Ignore>"
    end, { expr = true, desc = "다음 변경 부분으로 이동" })

    map("n", "[c", function()
      if vim.wo.diff then
        return "[c"
      end
      vim.schedule(function()
        gs.nav_hunk("prev")
      end)
      return "<Ignore>"
    end, { expr = true, desc = "이전 변경 부분으로 이동" })

    -- 액션
    map("n", "<leader>hs", gs.stage_hunk, { desc = "현재 변경 스테이징 또는 해제" })
    map("n", "<leader>hr", gs.reset_hunk, { desc = "Hunk 리셋" })
    -- "x": "v"로 걸면 select 모드(스니펫 placeholder)에서도 <Space>hs/hr이 가로챈다
    map("x", "<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "선택 부분 스테이징" })
    map("x", "<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "선택 부분 리셋" })
    map("n", "<leader>hS", gs.stage_buffer, { desc = "버퍼 전체 스테이징" })
    map("n", "<leader>hR", gs.reset_buffer, { desc = "버퍼 전체 리셋" })
    map("n", "<leader>hp", gs.preview_hunk, { desc = "Hunk 미리보기" })
    map("n", "<leader>hb", function()
      gs.blame_line({ full = true })
    end, { desc = "전체 blame 보기" })
    map("n", "<leader>tb", gs.toggle_current_line_blame, { desc = "현재 줄 blame 토글" })
    map("n", "<leader>hd", gs.diffthis, { desc = "현재 파일 diff" })
    map("n", "<leader>hD", function()
      gs.diffthis("~")
    end, { desc = "HEAD와 diff 비교" })
    map("n", "<leader>td", gs.preview_hunk_inline, { desc = "현재 변경을 본문에서 미리보기" })
  end,
})
