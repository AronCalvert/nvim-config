-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Prose settings for markdown (LazyVim already turns on wrap + spell).
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_markdown_prose", { clear = true }),
  pattern = { "markdown", "markdown.mdx", "text" },
  callback = function(ev)
    local o = vim.opt_local
    o.linebreak = true -- wrap at word boundaries, not mid-word
    o.breakindent = true -- wrapped lines keep list/quote indentation
    o.textwidth = 0 -- never hard-wrap while typing
    o.conceallevel = 2 -- hide markup like **, _ and link URLs
    o.smoothscroll = true -- scroll long wrapped paragraphs line by line
    -- Quiet page for writing: no line numbers or sign/icon margin.
    -- (Grammar/lint issues still show as underlines; ]d jumps to them,
    -- <leader>cd shows the message, <leader>ca fixes.)
    o.number = false
    o.relativenumber = false
    o.signcolumn = "no"
    -- Don't auto-format prose on save (toggle back with <leader>uf).
    vim.b[ev.buf].autoformat = false
  end,
})
