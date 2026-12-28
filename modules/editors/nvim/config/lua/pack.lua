-- Plugins installed by vim.pack but not loaded at startup. lazy_load() loads
-- one the first time a feature needs it.
local lazy_plugins = {
  ["aerial.nvim"] = true,
  ["otter.nvim"] = true,
  ["nvim-dap"] = true,
  ["nvim-nio"] = true,
  ["nvim-dap-ui"] = true,
  ["nvim-dap-python"] = true,
}

-- Colorschemes with no plugin/ files: put them on runtimepath so :colorscheme
-- and the picker see them, without loading anything.
local rtp_only_plugins = {
  ["neovim-ayu"] = true,
  ["kanso.nvim"] = true,
  ["aquavium.nvim"] = true,
}

local lazy_loaded = {}
local function lazy_load(...)
  for _, name in ipairs({ ... }) do
    if not lazy_loaded[name] then
      vim.cmd.packadd(name)
      lazy_loaded[name] = true
    end
  end
end

-- Install and load plugins before configuring them.
if vim.fn.has("nvim-0.12") == 0 then
  error("This configuration requires Neovim 0.12 or newer (vim.pack and native LSP config).")
end

local plugins = {
  {
    src = "https://github.com/uhs-robert/oasis.nvim",
    version = "v6.1.0",
  },
  "https://github.com/folke/snacks.nvim",
  "https://github.com/nvim-mini/mini.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/akinsho/bufferline.nvim",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  {
    src = "https://github.com/Saghen/blink.cmp",
    version = vim.version.range("^1"),
  },
  "https://github.com/rafamadriz/friendly-snippets",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/windwp/nvim-autopairs",
  "https://github.com/folke/todo-comments.nvim",
  "https://codeberg.org/andyg/leap.nvim",
  "https://github.com/stevearc/aerial.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/refractalize/oil-git-status.nvim",
  "https://github.com/jmbuhr/otter.nvim",
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/rcarriga/nvim-dap-ui",
  "https://github.com/mfussenegger/nvim-dap-python",
  "https://github.com/m4xshen/smartcolumn.nvim",
  "https://github.com/Shatur/neovim-ayu",
  "https://github.com/webhooked/kanso.nvim",
  "https://github.com/t-b-t-nchos/aquavium.nvim",
}

-- Set this flag before loading init.lua when Nix supplies the plugin,
-- parsers, and queries on runtimepath.
if not vim.g.nix_treesitter then
  plugins[#plugins + 1] = "https://github.com/nvim-treesitter/nvim-treesitter"
end

vim.pack.add(plugins, {
  confirm = false,
  load = function(plugin)
    local name = plugin.spec.name
    if rtp_only_plugins[name] then
      vim.opt.runtimepath:append(plugin.path)
    elseif not lazy_plugins[name] then
      vim.cmd.packadd(name)
    end
  end,
})

-- Only this config's plugins, so a leftover install is never updated.
vim.api.nvim_create_user_command("PackUpdate", function()
  local names = {}
  for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
    if plugin.active then
      names[#names + 1] = plugin.spec.name
    end
  end
  vim.pack.update(names)
end, { desc = "Review updates for this config's active plugins" })

return { load = lazy_load }
