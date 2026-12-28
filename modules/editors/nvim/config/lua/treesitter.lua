-- Nix supplies the plugin, parsers, and queries on runtimepath. Skip setup
-- in that mode so the local install directory is not prepended ahead of them.
if not vim.g.nix_treesitter then
  local treesitter = require("nvim-treesitter")
  treesitter.setup({
    install_dir = vim.fn.stdpath("data") .. "/site",
  })

  -- Portable installs compile parsers locally; Nix provides prebuilt ones.
  -- Check the build tools before starting a separate failing job per parser.
  vim.schedule(function()
    local path = vim.api.nvim_get_runtime_file("treesitter-parsers.json", false)[1]
    local parsers = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
    local installed = treesitter.get_installed("parsers")
    local missing = vim.tbl_filter(function(parser)
      return not vim.list_contains(installed, parser)
    end, parsers)
    if #missing == 0 then
      return
    end

    local missing_tools = {}
    for _, tool in ipairs({ "tree-sitter", "curl", "tar" }) do
      if vim.fn.executable(tool) == 0 then
        missing_tools[#missing_tools + 1] = tool
      end
    end

    -- RB supplies Zig for hosts without a system compiler. Keep an explicit
    -- CC override or the platform's default compiler when available.
    if not vim.env.CC and vim.fn.executable("cc") == 0 and vim.fn.executable("zig") == 1 then
      vim.env.CC = "zig cc"
      -- tree-sitter passes a Rust target triple that Zig does not accept.
      -- CFLAGS comes after that argument; build for this host instead.
      vim.env.CFLAGS = (vim.env.CFLAGS or "") .. " -target native"
    end
    local compiler = vim.split(vim.env.CC or "cc", "%s+", { trimempty = true })[1] or "cc"
    if vim.fn.executable(compiler) == 0 then
      missing_tools[#missing_tools + 1] = "C compiler (install zig through RB or set CC)"
    end

    if #missing_tools > 0 then
      vim.notify(
        "Treesitter parser installation skipped. Missing: " .. table.concat(missing_tools, ", "),
        vim.log.levels.WARN
      )
    else
      treesitter.install(missing)
    end
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("michael_treesitter", { clear = true }),
  callback = function(event)
    local language = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
    if not language then
      return
    end

    if pcall(vim.treesitter.start, event.buf, language) then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.opt_local.foldmethod = "expr"
      -- Neovim can reuse a buffer when its filetype changes.
      vim.b[event.buf].undo_ftplugin = (vim.b[event.buf].undo_ftplugin or "")
        .. "\nsetlocal foldmethod< foldexpr< indentexpr<"
    end
  end,
})
