return {
  "openclaw.nvim",
  lazy = true,
  keys = {
    { "<leader>oa", function() require("openclaw").ask("@this") end, desc = "Ask OpenClaw (selection)" },
    { "<leader>oA", function() require("openclaw").ask_buffer() end, desc = "Ask OpenClaw (buffer)" },
    { "<leader>o/", function() require("openclaw").select() end, desc = "OpenClaw select prompt" },
  },
  opts = {
    -- OpenClaw Gateway URL (Tailscale or local)
    url = "ws://localhost:18789",
    token = "ТВОЙ_ТОКЕН",
    -- Default prompt prefix
    prompt_prefix = "Объясни этот код:",
    -- Auto-deliver responses
    deliver = true,
  },
  config = function(_, opts)
    require("openclaw").setup(opts)
  end,
}
