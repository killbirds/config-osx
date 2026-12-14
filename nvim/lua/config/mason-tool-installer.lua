-- :MasonToolsInstall로 수동 설치한다. ruff는 Homebrew 설치본을 사용한다.
require("mason-tool-installer").setup({
  ensure_installed = { "selene", "stylua", "prettier" },
  auto_update = false,
  run_on_start = false,
  -- 모두 Mason 패키지 이름이므로 다른 플러그인의 이름 변환은 필요 없다.
  integrations = {
    ["mason-lspconfig"] = false,
    ["mason-null-ls"] = false,
    ["mason-nvim-dap"] = false,
  },
})
