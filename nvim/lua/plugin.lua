-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- lazy-lock.json은 머신마다 따로 관리한다.
require("lazy").setup({
  spec = { { import = "plugins" } },
  install = { colorscheme = { "catppuccin" } },
  checker = { enabled = false },
  ui = {
    border = "rounded",
    title = "Lazy Plugin Manager",
    backdrop = 80, -- 배경 어둡게 설정 (0-100)
    icons = {
      loaded = "●",
      not_loaded = "○",
      cmd = " ",
      config = "",
      event = "",
      ft = " ",
      init = " ",
      keys = " ",
      plugin = " ",
      runtime = " ",
      require = "󰢱 ",
      source = " ",
      start = "",
      task = "✔ ",
      lazy = "󰒲 ",
    },
  },
  performance = {
    rtp = {
      reset = false,
      disabled_plugins = {
        "gzip",
        "matchit",
        -- matchparen은 괄호 짝 하이라이트이므로 비활성화하지 않는다
        "netrwPlugin",
        "tarPlugin",
        "tutor",
        "zip",
      },
    },
  },
  change_detection = { notify = false },
})

if vim.env.NVIM_PROFILE then
  vim.cmd("profile start /tmp/nvim-profile.log")
  vim.cmd("profile file *")
  vim.cmd("profile func *")
end
