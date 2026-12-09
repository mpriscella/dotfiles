return {
  "mfussenegger/nvim-dap",
  dependencies = {
    { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
  },
  keys = {
    {
      "<leader>db",
      function() require("dap").toggle_breakpoint() end,
      desc = "[D]ebug: toggle [b]reakpoint",
    },
    {
      "<leader>dc",
      function() require("dap").continue() end,
      desc = "[D]ebug: [c]ontinue / start",
    },
    {
      "<leader>di",
      function() require("dap").step_into() end,
      desc = "[D]ebug: step [i]nto",
    },
    {
      "<leader>do",
      function() require("dap").step_over() end,
      desc = "[D]ebug: step [o]ver",
    },
    {
      "<leader>dO",
      function() require("dap").step_out() end,
      desc = "[D]ebug: step [O]ut",
    },
    {
      "<leader>du",
      function() require("dapui").toggle() end,
      desc = "[D]ebug: toggle [u]i",
    },
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")
    -- Adapter binaries are declared in the language manifest, which the
    -- nvim-languages flake check resolves against the Nix-built PATH.
    local languages = require("custom.languages")

    dapui.setup()
    dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
    dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
    dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

    -- A home-manager wrapper around vscode-php-debug (see php.nix). Guest
    -- Xdebug connects back on the standard port 9003.
    dap.adapters.php = {
      type = "executable",
      command = languages.adapter_bin("php"),
    }
    dap.configurations.php = {
      {
        type = "php",
        request = "launch",
        name = "Listen for Xdebug",
        port = 9003,
      },
    }

    -- lldb-dap ships with pkgs.lldb (see home.nix) and serves Zig and Rust.
    dap.adapters.lldb = {
      type = "executable",
      command = languages.adapter_bin("lldb"),
      name = "lldb",
    }
    -- Zig puts binaries in zig-out/bin by default, hence the prompt's
    -- prefill. Debug info needs a non-stripped build (zig build's default
    -- Debug mode is fine).
    dap.configurations.zig = {
      {
        name = "Launch binary",
        type = "lldb",
        request = "launch",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/zig-out/bin/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
        args = {},
      },
    }
    -- Same lldb-dap adapter. Cargo's debug profile keeps debug info, so
    -- `cargo build` (not --release) produces a debuggable binary.
    dap.configurations.rust = {
      {
        name = "Launch binary",
        type = "lldb",
        request = "launch",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
        args = {},
      },
    }
  end,
}
