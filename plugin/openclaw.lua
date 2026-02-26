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
    url = "ws://100.94.174.31:18789",
    token = "2ad5ebdaa4cae8154fb344b447c4e9415b07283e3fd5a4cb",
    -- Default prompt prefix
    prompt_prefix = "Объясни этот код:",
    -- Auto-deliver responses
    deliver = true,
  },
  config = function(_, opts)
    require("openclaw").setup(opts)
  end,
}
