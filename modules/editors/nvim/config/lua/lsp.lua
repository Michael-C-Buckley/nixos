local pack = require("pack")

local otter_ready = false
vim.keymap.set("n", "<leader>lo", function()
  if not otter_ready then
    pack.load("otter.nvim")
    require("otter").setup()
    otter_ready = true
  end
  require("otter").activate()
end, {
  silent = true,
  desc = "Activate embedded-language LSP",
})

local servers = {
  lua_ls = {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
    before_init = function(_, config)
      -- Merge project settings while keeping Neovim's runtime in the library.
      local path = config.root_dir and (config.root_dir .. "/.config/luarc.json")
      if not path or vim.fn.filereadable(path) ~= 1 then
        return
      end

      local ok, project_settings = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
      if not ok or type(project_settings) ~= "table" then
        vim.notify("Invalid LuaLS settings in " .. path, vim.log.levels.WARN)
        return
      end

      local workspace = project_settings.workspace
      if type(workspace) == "table" and vim.islist(workspace.library) then
        workspace.library = vim.list_extend(vim.deepcopy(config.settings.Lua.workspace.library), workspace.library)
      end
      config.settings.Lua = vim.tbl_deep_extend("force", config.settings.Lua, project_settings)
    end,
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
      },
    },
  },
  nil_ls = {
    cmd = { "nil" },
    filetypes = { "nix" },
    root_markers = { "flake.nix", ".git" },
    settings = {
      ["nil"] = {
        formatting = { command = { "nixfmt" } },
        nix = {
          flake = {
            autoArchive = true,
            nixpkgsInputName = "nixpkgs",
            maxMemoryMB = 4096,
          },
        },
      },
    },
  },
  zuban = {
    cmd = { "zuban", "server" },
    root_markers = { "pyproject.toml", ".git" },
    filetypes = { "python" },
  },
  basedpyright = {
    cmd = { "basedpyright-langserver", "--stdio" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
    settings = {
      basedpyright = {
        typeCheckingMode = "standard",
        analysis = {
          autoSearchPaths = true,
          diagnosticMode = "openFilesOnly",
          useLibraryCodeForTypes = true,
        },
      },
    },
  },
  ruff = {
    cmd = { "ruff", "server" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", "setup.py", ".git" },
    on_attach = function(client)
      client.server_capabilities.hoverProvider = false
    end,
  },
  -- Nib is a new server from manic systems
  nib = {
    cmd = { "nib", "lsp" },
    filetypes = { "nix" },
    root_markers = { ".nib.toml", ".nib", "flake.nix", ".git" },
    -- Optional, see the editor settings in configuration.md.
    settings = {
      nib = {
        configuration = { lint = { ignore = { "unused-with" } } },
      },
    },
  },
  gopls = {
    cmd = { "gopls" },
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    root_markers = { "go.work", "go.mod", ".git" },
  },
  bashls = {
    cmd = { "bash-language-server", "start" },
    filetypes = { "bash", "sh", "zsh" },
    root_markers = { ".git" },
  },
  yamlls = {
    cmd = { "yaml-language-server", "--stdio" },
    filetypes = { "yaml" },
    root_markers = { ".git" },
  },
  jsonls = {
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = { "json", "jsonc" },
    root_markers = { ".git" },
  },
  nushell = {
    cmd = { "nu", "--lsp" },
    filetypes = { "nu" },
    root_markers = { ".git" },
  },
  -- Spelling and grammar in prose, and in comments for code filetypes.
  harper_ls = {
    cmd = { "harper-ls", "--stdio" },
    filetypes = {
      "bash",
      "gitcommit",
      "go",
      "lua",
      "markdown",
      "nix",
      "python",
      "rust",
      "sh",
      "text",
      "toml",
    },
    -- harper-ls only recognizes shell scripts by their LSP language ID.
    get_language_id = function(_, filetype)
      return (filetype == "sh" or filetype == "bash") and "shellscript" or filetype
    end,
    root_markers = { ".git" },
    on_attach = function(client)
      vim.diagnostic.config({ virtual_lines = false }, vim.lsp.diagnostic.get_namespace(client.id))
    end,
    settings = {
      ["harper-ls"] = {
        dialect = "British",
        linters = {
          LongSentences = false,
          SentenceCapitalization = false,
        },
      },
    },
  },
}

-- basedpyright is only a fallback for when zuban is unavailable.
if vim.fn.executable(servers.zuban.cmd[1]) == 1 then
  servers.basedpyright = nil
end

local missing = {}
for name, config in pairs(servers) do
  vim.lsp.config(name, config)

  if vim.fn.executable(config.cmd[1]) == 1 then
    vim.lsp.enable(name)
  else
    table.insert(missing, config.cmd[1])
  end
end
table.sort(missing)

vim.api.nvim_create_user_command("LspMissing", function()
  if #missing == 0 then
    vim.notify("All configured language servers are available.")
    return
  end
  vim.notify("Missing language-server commands: " .. table.concat(missing, ", "), vim.log.levels.WARN)
end, { desc = "Show configured language servers missing from PATH" })

-- Neovim already maps K to hover on attach; these add leader aliases for
-- the default grn and gra.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("michael_lsp_attach", { clear = true }),
  callback = function(event)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = event.buf, silent = true, desc = "LSP: " .. desc })
    end

    map("<leader>rn", vim.lsp.buf.rename, "Rename")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
  end,
})
