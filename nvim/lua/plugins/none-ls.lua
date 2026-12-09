-- none-ls is a fork of the now deprecated nulls-ls -
-- it wraps non-lsp formatters and linters so that neo-vim-lsp can use them as if they were and lsp
return {
  "nvimtools/none-ls.nvim",
  config = function()
    local null_ls = require("null-ls")

    null_ls.setup({
      sources = {
        -- Lua is formatted by the stylua LSP that mason-lspconfig enables
        null_ls.builtins.formatting.prettier,
        null_ls.builtins.completion.spell,
      },
    })

    -- Use exactly one formatter per buffer, otherwise every attached client formats in turn:
    -- none-ls (prettier) when it supports the filetype, stylua for Lua, ruff for Python,
    -- else the language server
    vim.keymap.set("n", "<leader>gf", function()
      local ft = vim.bo.filetype
      local has_nls = #require("null-ls.sources").get_available(ft, null_ls.methods.FORMATTING) > 0
      vim.lsp.buf.format({
        filter = function(client)
          if has_nls then
            return client.name == "null-ls"
          end
          if ft == "lua" then
            return client.name == "stylua"
          end
          if ft == "python" then
            return client.name == "ruff"
          end
          return true
        end,
      })
    end, { desc = "Format buffer" })
  end,
}
