return {
  {
    -- Pick a Python virtualenv (.venv, uv, poetry, pyenv, conda, ...) for the LSP
    "linux-cultist/venv-selector.nvim",
    branch = "main",
    ft = "python",
    cmd = "VenvSelect",
    dependencies = { "ibhagwan/fzf-lua" },
    keys = {
      { "<leader>cv", "<cmd>VenvSelect<cr>", ft = "python", desc = "Select Python venv" },
    },
    opts = {},
  },
}
