-- Live GitHub-style preview of the current markdown file in the browser
-- (supports mermaid and math). Updates as you type.
return {
  "iamcco/markdown-preview.nvim",
  cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
  ft = { "markdown" },
  -- Downloads the prebuilt preview server. The plugin must be loaded first
  -- because it is lazy-loaded and the install function lives in its autoload.
  build = function()
    require("lazy").load({ plugins = { "markdown-preview.nvim" } })
    vim.fn["mkdp#util#install"]()
  end,
  keys = {
    { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Toggle browser preview" },
  },
}
