return {
  "mgierada/lazydocker.nvim",
  dependencies = { "akinsho/toggleterm.nvim" },
  config = function()
    require("lazydocker").setup({
      border = "curved",
    })
  end,
  keys = {
    { "<leader>ld", "<cmd>Lazydocker<cr>", desc = "LazyDocker" },
  },
}
