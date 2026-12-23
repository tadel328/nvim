-- Mason package names (see :Mason)
local tools = {
  -- LSP
  "lua-language-server",
  "pyright",
  "ruff",
  "typescript-language-server",
  "eslint-lsp",
  "gopls",
  "clangd",
  "rust-analyzer",
  "bash-language-server",
  "json-lsp",
  "yaml-language-server",
  "neocmakelsp", -- CMakeLists.txt
  -- Frontend
  "tailwindcss-language-server",
  "css-lsp",
  "html-lsp",
  "emmet-language-server",
  -- Formatter
  "stylua",
  "prettier",
  "goimports",
  "gofumpt",
  "clang-format",
  "shfmt",
  "gersemi", -- CMake
}

return {
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "mason-org/mason-lspconfig.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      -- Completion capabilities for every server
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      -- Let servers watch files (new packages in node_modules, tsconfig/tailwind
      -- config changes...) without restarting. Neovim turns this off on Linux by
      -- default; only enable it when the fast inotify backend is available.
      if vim.fn.has("linux") == 1 and vim.fn.executable("inotifywait") == 1 then
        capabilities = vim.tbl_deep_extend("force", capabilities, {
          workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
        })
        -- inotifywait watches recursively; a folder that is created and removed
        -- right away (temp/build dirs) makes it print "Couldn't watch ...: No such
        -- file or directory". Harmless, so hide it (real errors still show).
        local notify = vim.notify
        vim.notify = function(msg, ...)
          if type(msg) == "string" and msg:match("^inotify: Couldn't watch .*No such file or directory") then
            return
          end
          return notify(msg, ...)
        end
      end
      vim.lsp.config("*", { capabilities = capabilities })

      -- Per-server settings
      vim.lsp.config("gopls", {
        settings = { gopls = { gofumpt = true, staticcheck = true } },
      })
      -- Python: use the project's virtualenv so imports resolve. Order:
      -- $VIRTUAL_ENV (activated shell) > nearest .venv / venv above the file
      -- (works for monorepos like src/python/.venv) > python on PATH.
      vim.lsp.config("pyright", {
        before_init = function(_, config)
          local venv = vim.env.VIRTUAL_ENV
          if not venv then
            local start = config.root_dir or vim.fn.expand("%:p:h")
            venv = vim.fs.find({ ".venv", "venv" }, {
              upward = true,
              type = "directory",
              path = start,
              stop = vim.fs.dirname(vim.env.HOME),
            })[1]
          end
          local python = venv and venv .. "/bin/python"
          if python and vim.fn.executable(python) == 1 then
            -- mutate in place: client.settings is this same table
            config.settings = config.settings or {}
            config.settings.python = config.settings.python or {}
            config.settings.python.pythonPath = python
          end
        end,
      })
      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy" },
      })

      -- Auto vim.lsp.enable() every server installed via Mason
      require("mason-lspconfig").setup({})

      require("mason-tool-installer").setup({
        ensure_installed = tools,
        run_on_start = true,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          local buf = args.buf
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
          end

          -- Let pyright handle hover; ruff only lints
          if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end

          -- Show LSP lists in fzf-lua (preview + filter); a single result jumps directly
          local fzf = function(picker)
            return function() require("fzf-lua")[picker]() end
          end
          map("gd", fzf("lsp_definitions"), "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("grr", fzf("lsp_references"), "References")
          map("gri", fzf("lsp_implementations"), "Implementations")
          map("grt", fzf("lsp_typedefs"), "Type definition")
          map("gO", fzf("lsp_document_symbols"), "Document symbols")
          map("<leader>fS", fzf("lsp_live_workspace_symbols"), "Workspace symbols")

          -- Rounded border for LSP popups (same look as <leader>cd)
          map("K", function()
            vim.lsp.buf.hover({ border = "rounded" })
          end, "Hover documentation")
          vim.keymap.set("i", "<C-s>", function()
            vim.lsp.buf.signature_help({ border = "rounded" })
          end, { buffer = buf, desc = "Signature help" })
          map("<leader>ch", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
          end, "Toggle inlay hints")
        end,
      })
    end,
  },
}
