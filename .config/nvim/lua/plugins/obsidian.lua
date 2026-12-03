return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  lazy = true,
  ft = "markdown",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  opts = {
    legacy_commands = false,
    workspaces = {
      {
        name = "notes",
        path = "~/notes",
      },
    },
    note_id_func = function()
      return require("obsidian.builtin").zettel_id()
    end,
    frontmatter = {
      enabled = true,
      func = function(note)
        return require("obsidian.builtin").frontmatter(note)
      end,
      sort = { "id", "aliases", "tags" },
    },
    templates = {
      enabled = true,
      folder = "Templates",
      date_format = "YYYY-MM-DD",
      time_format = "HH:mm",
    },
    note = {
      template = "Default.md",
    },
    daily_notes = {
      folder = "Dailies",
      date_format = "YYYY-MM-DD",
      alias_format = "%B %-d, %Y",
      template = "Daily.md",
      default_tags = { "daily" },
      workdays_only = false,
    },
    ui = {
      enable = false, -- let render-markdown handle visuals
    },
    mappings = {
      ["gf"] = {
        action = function()
          return require("obsidian").util.gf_passthrough()
        end,
        opts = { noremap = false, expr = true, buffer = true },
      },
    },
  },
}
