return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin-mocha" },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      color_overrides = {
        mocha = {
          base = "#000000",
          mantle = "#0c1015",
          crust = "#080b0f",
          surface0 = "#202832",
          surface1 = "#374351",
          surface2 = "#516070",
          overlay0 = "#788694",
          subtext0 = "#a3afbd",
          text = "#d6dde6",
          blue = "#92b9e3",
        },
      },
      highlight_overrides = {
        mocha = function(c)
          return {
            LineNr = { fg = c.surface2 },
            WinSeparator = { fg = c.surface0 },
            FloatBorder = { fg = c.surface1, bg = c.mantle },
            SnacksDashboardHeader = { fg = "#728da9" },
            SnacksDashboardIcon = { fg = c.blue },
            SnacksDashboardDesc = { fg = c.text },
            SnacksDashboardKey = { fg = c.blue },
            SnacksDashboardFooter = { fg = c.overlay0 },
            SnacksDashboardSpecial = { fg = c.subtext0 },
            SnacksPickerPrompt = { fg = c.blue },
          }
        end,
      },
    },
  },
}
