-- Make the writing shortcuts (lua/config/notes.lua) easy to see:
-- a named, red "notes" group with icons in the Space popup, and the three
-- "new" actions on the start screen.
return {
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>n", group = "notes", icon = { icon = "󰠮 ", hl = "HorizonRed" } },
        { "<leader>nm", icon = { icon = "󰈙 ", hl = "HorizonRed" } },
        { "<leader>nb", icon = { icon = "󰂺 ", hl = "HorizonRed" } },
        { "<leader>na", icon = { icon = "󰏫 ", hl = "HorizonRed" } },
        { "<leader>ne", icon = { icon = "󰈝 ", hl = "HorizonRed" } },
        { "<leader>nf", icon = { icon = "󰍉 ", hl = "HorizonRed" } },
        { "<leader>nc", icon = { icon = "󰑩 ", hl = "HorizonRed" } },
        { "<leader>ng", icon = { icon = "󰱼 ", hl = "HorizonRed" } },
      },
    },
  },
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      -- Put the writing actions at the top of the start-screen menu.
      local keys = opts.dashboard.preset.keys
      local notes = function(fn) return function() require("config.notes")[fn]() end end
      table.insert(keys, 1, { icon = "󰈙 ", key = "m", desc = "New Minutes", action = notes("minutes") })
      table.insert(keys, 2, { icon = "󰂺 ", key = "b", desc = "Book Note", action = notes("book") })
      table.insert(keys, 3, { icon = "󰏫 ", key = "a", desc = "Article", action = notes("article") })
    end,
  },
}
