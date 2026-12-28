local pack = require("pack")

-- Debugging: nvim-dap, its UI, and the Python adapter are configured by the
-- first DAP keymap instead of at startup.
local configured = false

local function setup()
  if configured then
    return
  end

  pack.load("nvim-nio", "nvim-dap", "nvim-dap-ui", "nvim-dap-python")

  local dap = require("dap")
  local dapui = require("dapui")
  local dap_python = require("dap-python")

  dapui.setup({
    icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
    layouts = {
      {
        elements = {
          { id = "scopes", size = 0.4 },
          { id = "breakpoints", size = 0.15 },
          { id = "stacks", size = 0.25 },
          { id = "watches", size = 0.2 },
        },
        size = 50,
        position = "left",
      },
      {
        elements = {
          { id = "repl", size = 0.5 },
          { id = "console", size = 0.5 },
        },
        size = 12,
        position = "bottom",
      },
    },
  })

  dap.listeners.after.event_initialized["dapui_config"] = function()
    dapui.open()
  end
  dap.listeners.before.event_terminated["dapui_config"] = function()
    dapui.close()
  end
  dap.listeners.before.event_exited["dapui_config"] = function()
    dapui.close()
  end

  vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
  vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
  vim.fn.sign_define("DapLogPoint", { text = "◉", texthl = "DiagnosticInfo" })
  vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticUnnecessary" })
  vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })

  -- Python: prefer uv; otherwise dap-python uses python3, which needs debugpy.
  dap_python.setup(vim.fn.executable("uv") == 1 and "uv" or nil)
  dap_python.test_runner = "pytest"

  dap.configurations.python = dap.configurations.python or {}

  table.insert(dap.configurations.python, {
    type = "python",
    request = "launch",
    name = "Launch file with arguments",
    program = "${file}",
    args = function()
      local input = vim.fn.input("Arguments: ")
      return vim.split(input, " ", { trimempty = true })
    end,
  })

  table.insert(dap.configurations.python, {
    type = "python",
    request = "launch",
    name = "Launch module (-m)",
    module = function()
      return vim.fn.input("Module name: ")
    end,
  })

  table.insert(dap.configurations.python, {
    type = "python",
    request = "attach",
    name = "Attach to running process",
    connect = {
      host = "127.0.0.1",
      port = function()
        return tonumber(vim.fn.input("Port [5678]: ")) or 5678
      end,
    },
  })
  configured = true
end

-- Every DAP mapping configures DAP before running its action.
local function map(mode, lhs, action, desc)
  vim.keymap.set(mode, lhs, function()
    setup()
    action()
  end, { silent = true, desc = "DAP: " .. desc })
end

-- Action that calls require(module)[method]() with no arguments.
local function call(module, method)
  return function()
    require(module)[method]()
  end
end

map("n", "<F5>", call("dap", "continue"), "Continue or start")
map("n", "<S-F5>", call("dap", "terminate"), "Terminate")
map("n", "<F9>", call("dap", "restart"), "Restart")
map("n", "<F10>", call("dap", "step_over"), "Step over")
map("n", "<F11>", call("dap", "step_into"), "Step into")
map("n", "<F12>", call("dap", "step_out"), "Step out")

map("n", "<leader>db", call("dap", "toggle_breakpoint"), "Toggle breakpoint")
map("n", "<leader>dB", function()
  require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, "Conditional breakpoint")
map("n", "<leader>dl", function()
  require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, "Set log point")
map("n", "<leader>dC", call("dap", "clear_breakpoints"), "Clear breakpoints")
map("n", "<leader>dr", call("dap.repl", "toggle"), "Toggle REPL")
map("n", "<leader>dt", call("dap", "run_to_cursor"), "Run to cursor")
map("n", "<leader>dx", call("dap", "terminate"), "Terminate")
map("n", "<leader>dd", call("dap", "run_last"), "Run last")
map({ "n", "t" }, "<M-d>", call("dapui", "toggle"), "Toggle UI")
map("n", "<leader>du", call("dapui", "toggle"), "Toggle UI")
map({ "n", "x" }, "<leader>dh", call("dapui", "eval"), "Evaluate under cursor")
map("n", "<leader>dp", function()
  require("dapui").eval(vim.fn.input("Expression: "))
end, "Evaluate expression")

map("n", "<leader>dm", call("dap-python", "test_method"), "Debug Python test method")
map("n", "<leader>dc", call("dap-python", "test_class"), "Debug Python test class")
map("x", "<leader>ds", call("dap-python", "debug_selection"), "Debug Python selection")
