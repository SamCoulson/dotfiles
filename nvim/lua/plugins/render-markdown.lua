-- Renders markdown in the buffer (headings, tables, code blocks, checkboxes).
-- The line under the cursor shows raw markdown so it can still be edited.
-- Relies on the markdown/markdown_inline treesitter parsers (see treesitter.lua).
return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
  ft = { "markdown" },
  opts = {},
  keys = {
    { "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle render" },
  },
}
