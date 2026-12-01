-- todo.txt support: sorting, marking tasks done, priorities, quick capture.
-- Sort / toggle done / cycle priority are also exposed as LSP code actions
-- (<leader>ca) by the plugin's in-process LSP server.
local function todotxt(fn)
  return function()
    require("todotxt")[fn]()
  end
end

return {
  "phrmendes/todotxt.nvim",
  ft = "todotxt",
  cmd = { "TodoTxt", "DoneTxt" },

  -- Runs at startup (before the plugin loads) so todo.txt/done.txt get the
  -- `todotxt` filetype, which is what lazy-loads the plugin.
  init = function()
    vim.filetype.add({
      filename = {
        ["todo.txt"] = "todotxt",
        ["done.txt"] = "todotxt",
      },
    })
  end,

  opts = {
    todotxt = vim.env.HOME .. "/todo.txt",
    donetxt = vim.env.HOME .. "/done.txt",
    max_priority = "C",
  },

  keys = {
    -- Available everywhere
    { "<leader>tt", "<cmd>TodoTxt<cr>", desc = "Toggle todo.txt" },
    { "<leader>tn", "<cmd>TodoTxt new<cr>", desc = "New todo entry" },
    { "<leader>tD", "<cmd>DoneTxt<cr>", desc = "Toggle done.txt" },

    -- Only inside todo.txt / done.txt buffers
    { "<leader>tx", todotxt("toggle_todo_state"), ft = "todotxt", desc = "Todo: toggle done" },
    { "<leader>tp", todotxt("cycle_priority"), ft = "todotxt", desc = "Todo: cycle priority" },
    { "<leader>tm", todotxt("move_done_tasks"), ft = "todotxt", desc = "Todo: move done tasks to done.txt" },
    { "<leader>tg", "<cmd>TodoTxt ghost<cr>", ft = "todotxt", desc = "Todo: toggle ghost text" },
    { "<leader>tss", todotxt("sort_tasks"), ft = "todotxt", desc = "Todo: sort (done, priority, text)" },
    { "<leader>tsp", todotxt("sort_tasks_by_priority"), ft = "todotxt", desc = "Todo: sort by priority" },
    { "<leader>tsj", todotxt("sort_tasks_by_project"), ft = "todotxt", desc = "Todo: sort by +project" },
    { "<leader>tsc", todotxt("sort_tasks_by_context"), ft = "todotxt", desc = "Todo: sort by @context" },
    { "<leader>tsd", todotxt("sort_tasks_by_due_date"), ft = "todotxt", desc = "Todo: sort by due date" },
  },
}
