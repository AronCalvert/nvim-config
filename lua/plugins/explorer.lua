-- Don't open the snacks file-tree sidebar when starting Neovim on a
-- directory (`nvim .`). It's still available on demand with <leader>e.
return {
  "folke/snacks.nvim",
  opts = {
    explorer = { replace_netrw = false },
  },
}
