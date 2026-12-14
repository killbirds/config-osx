local mason_lspconfig = require("mason-lspconfig")

-- pyright는 Homebrew, rust-analyzer는 프로젝트의 rustup 툴체인을 사용한다.
-- oxlint는 프로젝트에 설정이 있는 경우에만 붙는다.
local servers = { "lua_ls", "ts_ls", "eslint", "oxlint", "marksman" }

-- config/nvim-lspconfig.lua가 이미 서버를 일괄 활성화했다.
-- 새로 설치한 서버만 열린 버퍼에 다시 연결하고, 사용자가 끈 서버는 건너뛴다.
require("mason-registry"):on(
  "package:install:success",
  vim.schedule_wrap(function(pkg)
    local server = mason_lspconfig.get_mappings().package_to_lspconfig[pkg.name]
    if server and vim.tbl_contains(servers, server) and vim.lsp.is_enabled(server) then
      vim.lsp.enable(server)
    end
  end)
)

mason_lspconfig.setup({
  ensure_installed = servers,
  automatic_enable = false,
})
