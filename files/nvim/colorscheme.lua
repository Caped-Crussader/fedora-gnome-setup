return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavour = "macchiato",
      -- let Ghostty's black, blurred background show through
      transparent_background = true,
      -- match the VS Code port of Catppuccin
      custom_highlights = function(c)
        local func = { fg = c.blue, style = { "italic" } }
        local type_ = { fg = c.yellow, style = { "italic" } }
        local param = { fg = c.maroon, style = { "italic" } }
        local prop = { fg = c.text }
        local key = { fg = c.blue }
        return {
          Function = func,
          ["@function"] = func,
          ["@function.call"] = func,
          ["@function.builtin"] = func,
          ["@function.method"] = func,
          ["@function.method.call"] = func,
          ["@lsp.typemod.function.defaultLibrary"] = func,
          ["@lsp.typemod.method.defaultLibrary"] = func,

          Type = type_,
          ["@type"] = type_,
          ["@type.definition"] = type_,

          ["@variable.parameter"] = param,

          ["@property"] = prop,
          ["@variable.member"] = prop,
          -- config-file and CSS keys are blue in VS Code
          ["@property.json"] = key,
          ["@property.yaml"] = key,
          ["@property.toml"] = key,
          ["@property.css"] = key,

          Operator = { fg = c.teal },
          ["@operator"] = { fg = c.teal },
        }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin-macchiato" },
  },
}
