local web = { "prettier" }

return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "Format",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      python = { "ruff_organize_imports", "ruff_format" },
      go = { "goimports", "gofumpt" },
      c = { "clang-format" },
      cpp = { "clang-format" },
      cmake = { "gersemi" },
      rust = { "rustfmt" }, -- ships with the Rust toolchain from mise
      sh = { "shfmt" },
      javascript = web,
      typescript = web,
      javascriptreact = web,
      typescriptreact = web,
      json = web,
      jsonc = web,
      scss = web,
      less = web,
      yaml = web,
      css = web,
      html = web,
      markdown = web,
    },
    format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    formatters = {
      -- Projects with their own .clang-format keep it; otherwise LLVM style
      -- with a 4-space indent (LLVM's default is 2)
      ["clang-format"] = {
        prepend_args = function(_, ctx)
          local own = vim.fs.find({ ".clang-format", "_clang-format" }, { upward = true, path = ctx.dirname })[1]
          if own then
            return {}
          end
          return { "--style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4, UseTab: Never, AccessModifierOffset: -4}" }
        end,
      },
    },
  },
}
