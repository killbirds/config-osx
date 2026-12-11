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

-- 참고: mapleader와 maplocalleader는 init.lua에서 설정됩니다.

-- lazy-lock.json은 lazy 기본 경로(~/.config/nvim)에 그대로 둔다.
-- 레포로 끌어와 추적해봤지만(a3b69f3) 업데이트가 잦아 노이즈만 커져서 되돌렸다.

-- Setup lazy.nvim with 0.11 optimizations
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "catppuccin" } },
  -- automatically check for plugin updates
  checker = {
    enabled = false,
    frequency = 86400, -- check once a day (0.11 최적화)
  },
  -- Neovim 0.11+ ui 개선 사항 적용
  ui = {
    border = "rounded", -- 0.11에서 winborder와 일관성 유지
    title = "Lazy Plugin Manager",
    backdrop = 80, -- 배경 어둡게 설정 (0-100)
    -- 0.11에서 개선된 아이콘 지원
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
    cache = {
      -- 현행 lazy.nvim의 cache 옵션은 enabled 뿐이다 (path/ttl은 무시됨)
      enabled = true,
    },
    reset_packpath = true, -- 패키지 경로 재설정으로 성능 향상
    rtp = {
      reset = false,
      disabled_plugins = {
        "gzip",
        "matchit",
        -- matchparen은 괄호 짝 하이라이트이므로 비활성화하지 않는다
        "netrwPlugin",
        "tarPlugin",
        "tutor",
        -- 0.13에서 zipPlugin.vim이 zip.lua(dir 위에 만든 읽기 전용 zip 탐색기)로 바뀌었다.
        -- 옛 이름 "zipPlugin"은 더 이상 아무것도 끄지 않는다.
        "zip",
        -- 0.13의 $VIMRUNTIME/plugin에 실제로 있는 이름만 둔다. 예전 목록의
        -- 2html_plugin, tohtml, getscript, logipat, rrhelper, spellfile_plugin, vimball은
        -- 더 이상 존재하지 않아 아무것도 끄지 않았다.
        -- 0.13에 새로 생긴 autoread(파일 감시)와 dir(디렉토리 목록)는 여기서 끄지 않고 각자
        -- 사정을 적은 곳에서 로드 가드로 끈다: config/autoread.lua, lua/init.lua.
      },
    },
  },
  -- 0.11 호환성 및 최적화 설정
  change_detection = {
    enabled = true,
    notify = false, -- 성능을 위해 알림 비활성화
  },
  -- 0.11 새로운 기능 활용
  dev = {
    path = "~/projects", -- 개발 플러그인 경로
    patterns = {}, -- 개발 모드에서 로드할 패턴
    fallback = false, -- fallback 비활성화로 성능 향상
  },
})

-- Neovim 0.11 추가 최적화 (분기 불필요)
-- 새로운 LSP 설정 방식 활용
-- 기본 LSP 구성은 config/nvim-lspconfig.lua에서 처리

-- 진단 설정은 config/diagnostics.lua에서 중앙 관리됨

-- 새로운 snippet 기능 활용 (0.11 기본 매핑)
-- <Tab>과 <S-Tab>은 기본적으로 매핑됨

-- 성능 모니터링을 위한 설정
if vim.env.NVIM_PROFILE then
  vim.cmd("profile start /tmp/nvim-profile.log")
  vim.cmd("profile file *")
  vim.cmd("profile func *")
end
