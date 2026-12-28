-- THEME
vim.o.background = "dark"

require("oasis").setup({
  style = "moonlight",
  integrations = {
    default_enabled = false,
    plugins = {
      gitsigns = true,
      mini = true,
      snacks = true,
    },
  },
})

vim.cmd.colorscheme("oasis-moonlight")

-- UI
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

require("bufferline").setup({
  options = {
    diagnostics = "nvim_lsp",
    always_show_bufferline = true,
  },
})

require("lualine").setup({
  options = {
    globalstatus = true,
    theme = "auto",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = { "lsp_status", "encoding", "fileformat", "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
  extensions = { "oil", "quickfix" },
})

require("smartcolumn").setup({
  colorcolumn = "80",
  disabled_filetypes = {
    "help",
    "text",
    "markdown",
    "oil",
    "snacks_picker_input",
    "snacks_picker_list",
  },
  custom_colorcolumn = {
    go = "120",
    nix = "110",
    python = { "80", "120" },
  },
})
