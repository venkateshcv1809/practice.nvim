-- Command router for :Practice.
-- Add a row to `commands`; M.run() and M.complete() bind to it automatically.
local M = {}

local function practice()
  return require("practice")
end

-- Registry

---@class PracticeCommand
---@field method string
---@field complete? fun(lead: string): string[]
---@field expand? boolean

---@type table<string, PracticeCommand>
local commands = {}

-- Dispatch

---@param opts { fargs: string[] }
function M.run(opts)
  local fargs = opts.fargs
  if #fargs == 0 then
    practice().home()
    return
  end

  local spec = commands[fargs[1]]
  if not spec then
    vim.notify("Unknown subcommand: " .. fargs[1], vim.log.levels.ERROR, { title = "practice.nvim" })
    return
  end

  local args = {}
  for i = 2, #fargs do
    local value = fargs[i]
    args[#args + 1] = spec.expand and vim.fn.expand(value) or value
  end
  practice()[spec.method](unpack(args))
end

-- Completion

---@param arg_lead string
---@param cmdline string
---@return string[]
function M.complete(arg_lead, cmdline)
  local name = cmdline:match("^Practice%s+(%S+)%s+")
  local spec = name and commands[name]
  if spec and spec.complete then
    return spec.complete(arg_lead)
  end
  if not cmdline:match("^Practice%s+%S*$") then
    return {}
  end

  local matches = {}
  for key in pairs(commands) do
    if vim.startswith(key, arg_lead) then
      matches[#matches + 1] = key
    end
  end
  table.sort(matches)
  return matches
end

return M
