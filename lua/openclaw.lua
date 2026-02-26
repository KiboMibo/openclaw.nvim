-- openclaw.nvim - OpenClaw integration for Neovim
-- @author: Kava
-- @license: MIT

local M = {}
local Job = require("plenary.job")

-- Default configuration
local config = {
  url = "ws://localhost:18789",
  token = "",
  prompt_prefix = "Объясни этот код:",
  deliver = true,
}

-- Setup function
function M.setup(opts)
  config = vim.tbl_deep_extend({}, config, opts or {})
end

-- Get visual selection or text under cursor
local function get_selection()
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\x16" then -- visual or block
    local start_pos = vim.fn.getpos("'<")
    local end_pos = vim.fn.getpos("'>")
    
    local start_line = start_pos[2]
    local end_line = end_pos[2]
    
    local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
    
    -- Adjust first and last lines for visual selection
    if mode == "v" then
      lines[#lines] = string.sub(lines[#lines], 1, end_pos[3])
      lines[1] = string.sub(lines[1], start_pos[3])
    end
    
    return table.concat(lines, "\n")
  elseif mode == "n" then
    -- Get current line
    local line = vim.api.nvim_get_current_line()
    local col = vim.fn.col(".")
    return string.sub(line, col)
  end
  return ""
end

-- Get current buffer content
local function get_buffer()
  return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
end

-- Get git diff
local function get_diff()
  local cmd = vim.fn.stdpath("data") .. "/lazy/plugged/fzf/bin/fzf"
  if vim.fn.executable("git") == 0 then
    return ""
  end
  
  local result = vim.fn.system("git diff --no-color 2>/dev/null")
  if vim.v.shell_error ~= 0 then
    return ""
  end
  return result
end

-- Get diagnostics
local function get_diagnostics()
  local diagnostics = vim.diagnostic.get(0)
  if #diagnostics == 0 then
    return ""
  end
  
  local lines = {}
  for _, d in ipairs(diagnostics) do
    table.insert(lines, string.format("Line %d: %s (%s)", d.lnum, d.message, d.severity))
  end
  return table.concat(lines, "\n")
end

-- Resolve placeholders
local function resolve_context(text)
  local resolved = text
  
  -- @this - selection or current line
  if resolved:match("@this") then
    local selection = get_selection()
    resolved = resolved:gsub("@this", selection ~= "" and selection or " ")
  end
  
  -- @buffer - full buffer
  if resolved:match("@buffer") then
    resolved = resolved:gsub("@buffer", get_buffer())
  end
  
  -- @diff - git diff
  if resolved:match("@diff") then
    resolved = resolved:gsub("@diff", get_diff())
  end
  
  -- @diagnostics - linter errors
  if resolved:match("@diagnostics") then
    resolved = resolved:gsub("@diagnostics", get_diagnostics())
  end
  
  return resolved
end

-- Build command
local function build_command(prompt)
  local context = resolve_context(prompt)
  
  local args = {
    "tui",
    "--token", config.token,
    "--url", config.url,
    "--message", context,
  }
  
  if config.deliver then
    table.insert(args, "--deliver")
  end
  
  return args
end

-- OpenClaw ask - main function
function M.ask(prompt)
  prompt = prompt or config.prompt_prefix
  local args = build_command(prompt)
  
  -- Run openclaw and show output
  local output = {}
  
  Job:new({
    command = "openclaw",
    args = args,
    on_stdout = function(_, line)
      table.insert(output, line)
    end,
    on_stderr = function(_, line)
      table.insert(output, line)
    end,
  }):sync()
  
  if #output > 0 then
    -- Show in floating window or replace
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, output)
    
    vim.api.nvim_buf_set_option(buf, "filetype", "markdown")
    
    vim.cmd("belowright split")
    vim.api.nvim_win_set_buf(0, buf)
  end
end

-- Ask with full buffer
function M.ask_buffer()
  local content = get_buffer()
  M.ask(config.prompt_prefix .. "\n\n```\n" .. content .. "\n```")
end

-- Select prompt (placeholder for now)
function M.select()
  vim.ui.select({
    "Объясни @this",
    "Исправь @diagnostics",
    "Review @diff",
    "Документируй @this",
  }, {
    prompt = "Выбери промпт:",
  }, function(choice)
    if choice then
      M.ask(choice)
    end
  end)
end

-- Toggle OpenClaw TUI (future)
function M.toggle()
  vim.cmd("vert terminal openclaw tui --token " .. config.token .. " --url " .. config.url)
end

return M
