local function panel()
  return {
    win = { position = "bottom", size = 10 },
    auto_preview = true,
    preview = { type = "main" },
  }
end

local lsp = panel()
lsp.auto_jump = true -- 결과가 하나면 바로 이동한다.

require("trouble").setup({
  modes = {
    diagnostics = panel(),
    lsp = lsp,
    symbols = panel(),
  },
})
