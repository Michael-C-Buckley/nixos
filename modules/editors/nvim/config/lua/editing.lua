require("nvim-autopairs").setup({
  map_cr = false,
})

require("todo-comments").setup()

vim.keymap.set("n", "]t", function()
  require("todo-comments").jump_next()
end, { silent = true, desc = "Next TODO comment" })

vim.keymap.set("n", "[t", function()
  require("todo-comments").jump_prev()
end, { silent = true, desc = "Previous TODO comment" })

vim.keymap.set("n", "<leader>xt", "<Cmd>TodoQuickFix<CR>", {
  silent = true,
  desc = "TODO comments",
})

-- Completion and snippets: set up on the first insert or command line, since
-- setup checks blink's Rust library (~15ms). blink's plugin/ file already
-- registers its LSP capabilities for every server at startup.
local blink_group = vim.api.nvim_create_augroup("michael_blink", { clear = true })
vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
  group = blink_group,
  callback = function()
    require("blink.cmp").setup({
      keymap = {
        preset = "default",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<CR>"] = { "accept", "fallback" },
      },
      completion = {
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 500,
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      snippets = { preset = "default" },
      signature = { enabled = true },
      fuzzy = { implementation = "prefer_rust" },
    })
    vim.api.nvim_clear_autocmds({ group = blink_group })
  end,
})

-- Formatting: the same formatters as .config/treefmt.toml, with LSP formatting
-- for other filetypes or when a formatter isn't on PATH.
require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    markdown = { "mdformat" },
    nix = { "nixfmt" },
    toml = { "taplo" },
  },
  default_format_opts = {
    lsp_format = "fallback",
  },
  formatters = {
    stylua = {
      -- stylua doesn't look in .config/ on its own; treefmt passes it explicitly.
      prepend_args = function(_, ctx)
        local root = vim.fs.root(ctx.filename, ".git")
        local config = root and root .. "/.config/stylua.toml"
        if config and vim.uv.fs_stat(config) then
          return { "--config-path", config }
        end
        return {}
      end,
    },
  },
})

local function format()
  require("conform").format()
end

-- Formatting only runs from this mapping; nothing formats on save.
vim.keymap.set({ "n", "x" }, "<M-f>", format, { silent = true, desc = "Format buffer or selection" })

vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap)", { desc = "Leap" })
vim.keymap.set("n", "S", "<Plug>(leap-from-window)", { desc = "Leap from window" })
