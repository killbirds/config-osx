require("mason").setup({
  PATH = "skip", -- lua/init.lua에서 이미 추가했다.
  ui = {
    icons = {
      package_installed = "✓",
      package_pending = "➜",
      package_uninstalled = "✗",
    },
    border = "rounded",
    width = 0.8,
    height = 0.8,
  },
})
