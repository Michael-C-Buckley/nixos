local function augroup(name)
  return vim.api.nvim_create_augroup("michael_" .. name, { clear = true })
end

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Oil and other URI handlers manage their own writes.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("create_parent_dirs"),
  callback = function(event)
    local path = vim.api.nvim_buf_get_name(event.buf)
    if vim.bo[event.buf].buftype ~= "" or path == "" or path:match("^%a[%w+.-]*://") then
      return
    end
    vim.fn.mkdir(vim.fs.dirname(path), "p")
  end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = augroup("check_external_changes"),
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup("terminal"),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})
