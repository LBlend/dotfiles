-- MDX: detect *.mdx files and highlight them with the markdown treesitter parser
vim.filetype.add({ extension = { mdx = "mdx" } })
vim.treesitter.language.register("markdown", "mdx")

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "markdown", "markdown_inline", "tsx", "javascript" } },
  },
}
