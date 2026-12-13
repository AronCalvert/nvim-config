-- Projects picker (<leader>fp, and "p" on the start screen).
-- Scans the XDG Projects folder (read from user-dirs.dirs, so renaming it
-- only needs changing there) plus Documents/Writing for multi-part pieces.
local function xdg(name, fallback)
  local out = vim.fn.systemlist({ "xdg-user-dir", name })[1]
  return (vim.v.shell_error == 0 and out and out ~= "" and out ~= vim.env.HOME) and out or fallback
end

return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      sources = {
        projects = {
          dev = { xdg("PROJECTS", "~/Projects"), "~/Documents/Writing" },
          max_depth = 3,
          -- Documents folders are projects in their own right (no git marker
          -- needed). Library (calibre) is left out on purpose.
          projects = vim.tbl_map(function(d) return xdg("DOCUMENTS", "~/Documents") .. "/" .. d end, {
            "Writing", "Reading", "Horizon", "PBP", "CATU", "Career", "Personal", "College",
          }),
        },
      },
    },
  },
}
