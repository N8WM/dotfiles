-- Godot debug adapter (the Godot editor serves it on port 6006)
return {
  "mfussenegger/nvim-dap",
  optional = true,
  opts = function()
    local dap = require("dap")
    dap.adapters.godot = {
      type = "server",
      host = "127.0.0.1",
      port = 6006,
    }
    dap.configurations.gdscript = {
      {
        type = "godot",
        request = "launch",
        name = "Launch scene",
        project = "${workspaceFolder}",
      },
    }
  end,
}
