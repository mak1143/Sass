-- LSP server configuration (idiomatic LazyVim spec).
-- Servers listed here are auto-installed via mason and set up by LazyVim,
-- so no manual require("lspconfig").setup() calls are needed.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      pyright = {
        settings = {
          python = {
            analysis = {
              -- Let pyright auto-discover project venvs instead of a
              -- hardcoded global extraPath.
              autoSearchPaths = true,
            },
          },
        },
      },
    },
  },
}