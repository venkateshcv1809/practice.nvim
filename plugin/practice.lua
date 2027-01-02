-- Entry point: register :Practice only; load the implementation when the command runs.
if vim.g.loaded_practice then
  return
end
vim.g.loaded_practice = true

vim.api.nvim_create_user_command("Practice", function(opts)
  require("practice.commands").run(opts)
end, {
  nargs = "*",
  complete = function(arg_lead, cmdline)
    return require("practice.commands").complete(arg_lead, cmdline)
  end,
  desc = "Open the practice menu, or run a practice subcommand",
})
