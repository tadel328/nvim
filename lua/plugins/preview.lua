return {
  {
    -- Render markdown inside the buffer: headings, lists, tables, code blocks, checkboxes
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    keys = {
      { "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle rendered view" },
    },
    opts = {},
  },
  {
    -- Live preview in the browser (markdown, html, asciidoc, svg); pure Lua, no node
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    dependencies = { "ibhagwan/fzf-lua" },
    keys = {
      { "<leader>mp", "<cmd>LivePreview start<cr>", desc = "Preview in browser" },
      { "<leader>ms", "<cmd>LivePreview close<cr>", desc = "Stop browser preview" },
    },
  },
}
