return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options.component_separators = { left = "", right = "" }
    opts.options.section_separators = { left = "", right = "" }
    opts.sections.lualine_z = {
      {
        function() return " " .. os.date("%H:%M") end,
        color = { bg = "#ff8800", fg = "#1e1e2e" },
      },
    }
  end,
}