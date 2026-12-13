-- Markdown / prose editing. Builds on LazyVim's lang.markdown extra
-- (render-markdown, markdown-preview, marksman, markdownlint-cli2).
local lint_config = vim.fn.stdpath("config") .. "/.markdownlint.yaml"

return {
  -- No markdownlint while writing: its formatting rules (blank lines, table
  -- pipes...) are noise in prose. The config is kept for manual formatting
  -- (<leader>cf), which still uses markdownlint-cli2 via conform below.
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters = opts.linters or {}
      opts.linters["markdownlint-cli2"] = { prepend_args = { "--config", lint_config } }
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = {}
      opts.linters_by_ft["markdown.mdx"] = {}
    end,
  },

  -- No prettier on markdown: it can reflow pandoc syntax ({=latex} blocks,
  -- ^[inline footnotes], {.class} attributes). Formatting is manual only
  -- (<leader>cf); format-on-save is switched off for markdown in autocmds.lua.
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters = {
        ["markdownlint-cli2"] = { prepend_args = { "--config", lint_config } },
      },
      formatters_by_ft = {
        ["markdown"] = { "markdownlint-cli2", "markdown-toc" },
        ["markdown.mdx"] = { "markdownlint-cli2", "markdown-toc" },
      },
    },
  },

  -- No diagnostic messages printed at the end of lines in prose files; they
  -- stay as underlines only. Code files keep the usual inline messages.
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local prose = { markdown = true, ["markdown.mdx"] = true, text = true }
      opts.diagnostics = opts.diagnostics or {}
      local vt = type(opts.diagnostics.virtual_text) == "table" and opts.diagnostics.virtual_text or {}
      vt.format = function(d)
        -- In prose, only show messages while the grammar check (<leader>nc) is on.
        if d.bufnr and prose[vim.bo[d.bufnr].filetype] and not vim.g.grammar_check then return nil end
        return d.message
      end
      opts.diagnostics.virtual_text = vt
    end,
  },

  -- Harper: fast, offline grammar and style checking (British English).
  -- Spelling is left to Neovim's own spell checker (en_gb).
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        harper_ls = {
          filetypes = { "markdown", "text", "gitcommit" },
          settings = {
            ["harper-ls"] = {
              dialect = "British",
              linters = {
                SpellCheck = false,
                SentenceCapitalization = false,
                LongSentences = false,
                OxfordComma = false, -- British style
                DisjointPrefixes = false, -- flags "post-war", "anti-war"
                SplitWords = false, -- flags \newpage, coinages like "statelet"
              },
              markdown = { IgnoreLinkTitle = true },
            },
          },
        },
      },
    },
  },

  -- In-buffer rendering tweaks.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      latex = { enabled = false }, -- raw LaTeX blocks stay as typed
      bullet = { right_pad = 1 },
    },
  },

  -- Word count in the statusline for prose buffers (selection count in visual mode).
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local prose = { markdown = true, text = true, gitcommit = true }
      table.insert(opts.sections.lualine_y, 1, {
        function()
          local wc = vim.fn.wordcount()
          local n = wc.visual_words or wc.words
          return n .. (n == 1 and " word" or " words")
        end,
        cond = function()
          return prose[vim.bo.filetype] ~= nil
        end,
      })
    end,
  },
}
