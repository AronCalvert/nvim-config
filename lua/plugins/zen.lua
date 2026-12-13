-- Proper distraction-free zen mode (<leader>uz).
-- Snacks' default backdrop is a see-through dimmed layer, so the windows
-- behind still show. A solid backdrop hides them completely. With
-- transparent = false the backdrop is coloured Normal-bg blended with black
-- at `blend` %, so 99 makes it match the editor background (100 disables it).
return {
  "folke/snacks.nvim",
  opts = {
    styles = {
      zen = {
        backdrop = { transparent = false, blend = 99 },
      },
    },
  },
}
