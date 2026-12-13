-- Minimal start screen: the Horizon Magazine mark, today's date with a thin
-- rule under it, then a tight menu (no blank line between entries).
-- The menu items are LazyVim's defaults.

-- Horizon Magazine mark (the minimal "line" logo), drawn with box-drawing and
-- quarter-block characters. The star is a Nerd Font glyph (U+F005).
-- Red taken from the logo PNG (#e63a3a).
local logo = {
  "┌──────────────────┐",
  "│             ▗▄███│",
  "│          ▗██████│",
  "│          ▗███████│",
  "│          ████████│",
  "└──────────────────┘",
}

return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      sections = {
        -- Built each time the dashboard opens, so the date is always current.
        function()
          vim.api.nvim_set_hl(0, "HorizonRed", { fg = "#e63a3a" })
          -- Menu icons in the same red as the sun.
          vim.api.nvim_set_hl(0, "SnacksDashboardIcon", { link = "HorizonRed" })
          -- Menu text in the normal text colour, shortcut letters in red.
          vim.api.nvim_set_hl(0, "SnacksDashboardDesc", { link = "Normal" })
          vim.api.nvim_set_hl(0, "SnacksDashboardKey", { link = "HorizonRed" })
          local items = {}
          for i, l in ipairs(logo) do
            table.insert(items, { text = { l, hl = "HorizonRed" }, align = "center", padding = i == #logo and 2 or 0 })
          end

          local date = os.date("%A · %-d %B")
          local rule = string.rep("─", vim.fn.strdisplaywidth(date) + 4)
          table.insert(items, { text = { date, hl = "SnacksDashboardHeader" }, align = "center" })
          table.insert(items, { text = { rule, hl = "NonText" }, align = "center", padding = 1 })
          return items
        end,
        { section = "keys", gap = 0 },
      },
    },
  },
}
