-- Writing workflow: minutes, book notes and articles (<leader>n…).
--   <leader>nm  new minutes        -> Documents/<Org>/YYYY-MM-DD <Name>.md
--   <leader>nb  new/open book note -> Documents/Reading/<Author> - <Title>.md
--   <leader>na  new/open article   -> Documents/Writing/<Title>.md
--   <leader>nf  find a note        <leader>ng  search inside notes
--   <leader>ne  export current file to Word or PDF (pandoc)
--   <leader>nc  grammar check on/off (Harper; off by default)
-- Templates live in ~/.config/nvim/templates. Placeholders: {{date}},
-- {{date_long}}, {{title}}, {{author}}, {{org}}, {{name}}, {{cursor}}.

local M = {}

local docs = vim.fn.expand("~/Documents")
local templates = vim.fn.stdpath("config") .. "/templates"
local orgs = { "Horizon", "PBP", "CATU" }
local default_meeting = { Horizon = "General Meeting", PBP = "Branch Meeting", CATU = "Meeting" }
local note_dirs = { docs .. "/Writing", docs .. "/Reading", docs .. "/Horizon", docs .. "/PBP", docs .. "/CATU" }

-- Strip characters that don't belong in file names.
local function clean(s)
  return (s:gsub("[/\\:*?\"<>|]", "-"):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Open `path`; if it doesn't exist yet, create it from a template first.
local function open_or_create(path, template, vars)
  local is_new = vim.fn.filereadable(path) == 0
  if is_new then
    vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
    local text = table.concat(vim.fn.readfile(templates .. "/" .. template), "\n")
    vars = vim.tbl_extend("force", { date = os.date("%Y-%m-%d"), date_long = os.date("%A %-d %B %Y") }, vars or {})
    text = text:gsub("{{([%w_]+)}}", function(k) return k == "cursor" and "{{cursor}}" or (vars[k] or "") end)
    vim.fn.writefile(vim.split(text, "\n"), path)
  end
  vim.cmd.edit(vim.fn.fnameescape(path))
  if is_new then
    -- Jump to {{cursor}} and remove the marker.
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for i, l in ipairs(lines) do
      local col = l:find("{{cursor}}", 1, true)
      if col then
        vim.api.nvim_buf_set_lines(0, i - 1, i, false, { (l:gsub("{{cursor}}", "", 1)) })
        vim.api.nvim_win_set_cursor(0, { i, col - 1 })
        vim.cmd.write()
        break
      end
    end
  end
end

function M.minutes()
  vim.ui.select(orgs, { prompt = "Minutes for" }, function(org)
    if not org then return end
    vim.ui.input({ prompt = "Meeting: ", default = default_meeting[org] }, function(name)
      if not name or name == "" then return end
      local file = string.format("%s/%s/%s %s.md", docs, org, os.date("%Y-%m-%d"), clean(name))
      local template = org == "Horizon" and "minutes-horizon.md" or "minutes.md"
      open_or_create(file, template, { org = org, name = name })
    end)
  end)
end

function M.book()
  vim.ui.input({ prompt = "Author (surname): " }, function(author)
    if not author or author == "" then return end
    vim.ui.input({ prompt = "Title: " }, function(title)
      if not title or title == "" then return end
      local file = string.format("%s/Reading/%s - %s.md", docs, clean(author), clean(title))
      open_or_create(file, "book.md", { author = author, title = title })
    end)
  end)
end

function M.article()
  vim.ui.input({ prompt = "Title: " }, function(title)
    if not title or title == "" then return end
    open_or_create(string.format("%s/Writing/%s.md", docs, clean(title)), "article.md", { title = title })
  end)
end

function M.export()
  local src = vim.api.nvim_buf_get_name(0)
  if not src:match("%.md$") then
    return vim.notify("Export works on Markdown files", vim.log.levels.WARN)
  end
  vim.cmd.write()
  vim.ui.select({ "Word (.docx)", "PDF" }, { prompt = "Export to" }, function(choice)
    if not choice then return end
    local ext = choice == "PDF" and "pdf" or "docx"
    local out = src:gsub("%.md$", "." .. ext)
    local cmd = { "pandoc", src, "-o", out }
    if ext == "pdf" then
      vim.list_extend(cmd, { "--pdf-engine=xelatex", "-V", "geometry:margin=2.5cm" })
    elseif src:find("/Documents/Horizon/", 1, true) then
      vim.list_extend(cmd, { "--reference-doc=" .. templates .. "/mrn-reference.docx" })
    end
    vim.notify("Exporting " .. vim.fn.fnamemodify(out, ":t") .. "…")
    vim.system(cmd, { text = true }, function(r)
      vim.schedule(function()
        if r.code == 0 then
          vim.notify("Exported: " .. out)
        else
          vim.notify("Export failed:\n" .. (r.stderr or ""), vim.log.levels.ERROR)
        end
      end)
    end)
  end)
end

-- <leader>n is LazyVim's Notification History; free it so <leader>n becomes
-- the "notes" group. Notification history is still on <leader>snh.
pcall(vim.keymap.del, "n", "<leader>n")

-- The Horizon red used by the dashboard and the notes icons, defined here too
-- so it exists even when Neovim is opened straight onto a file.
vim.api.nvim_set_hl(0, "HorizonRed", { fg = "#e63a3a", default = true })

local map = function(lhs, fn, desc) vim.keymap.set("n", lhs, fn, { desc = desc }) end
map("<leader>nm", M.minutes, "New minutes")
map("<leader>nb", M.book, "Book note (new/open)")
map("<leader>na", M.article, "Article (new/open)")
map("<leader>ne", M.export, "Export to Word/PDF")
-- Grammar check (Harper) is off by default so writing stays quiet; <leader>nc
-- turns it on to review a piece before sending, then off again.
vim.g.grammar_check = false
local function apply_grammar()
  for _, c in ipairs(vim.lsp.get_clients({ name = "harper_ls" })) do
    for _, pull in ipairs({ false, true }) do
      vim.diagnostic.enable(vim.g.grammar_check, { ns_id = vim.lsp.diagnostic.get_namespace(c.id, pull) })
    end
  end
end
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_grammar_check", { clear = true }),
  callback = function(ev)
    local c = vim.lsp.get_client_by_id(ev.data.client_id)
    if c and c.name == "harper_ls" then vim.schedule(apply_grammar) end
  end,
})
apply_grammar() -- covers Harper having attached before this file loaded
Snacks.toggle.new({
  id = "grammar_check",
  name = "Grammar Check",
  get = function() return vim.g.grammar_check end,
  set = function(on) vim.g.grammar_check = on; apply_grammar() end,
}):map("<leader>nc")

map("<leader>nf", function() Snacks.picker.files({ dirs = note_dirs, ft = "md" }) end, "Find note")
map("<leader>ng", function() Snacks.picker.grep({ dirs = note_dirs }) end, "Search notes")

return M
