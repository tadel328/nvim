return {
  {
    -- Markdown rendering. Off in the buffer you edit; <leader>mv opens a rendered
    -- copy in a split on the right that follows your edits and cursor.
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    keys = {
      {
        "<leader>mv",
        function()
          local preview = require("render-markdown.core.preview")
          local manager = require("render-markdown.core.manager")
          local src = vim.api.nvim_get_current_buf()
          local was_open = preview.buffers[src] ~= nil
          preview.open(src) -- toggles the split
          if was_open then
            return
          end
          local dst = preview.buffers[src]
          if not dst then
            return
          end
          manager.set_buf(dst, true) -- render only the preview copy
          -- show the line under the cursor rendered too (not as raw markdown)
          require("render-markdown.state").get(dst).anti_conceal.enabled = false
          for _, win in ipairs(vim.fn.win_findbuf(dst)) do
            vim.wo[win].wrap = true
            vim.wo[win].linebreak = true
            vim.wo[win].number = false
            vim.wo[win].relativenumber = false
            vim.wo[win].signcolumn = "no"
            vim.wo[win].cursorline = false
          end
          -- closing the preview re-enables rendering in the source: keep it raw
          vim.api.nvim_create_autocmd("BufWipeout", {
            buffer = dst,
            once = true,
            callback = function()
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(src) then
                  manager.set_buf(src, false)
                end
              end)
            end,
          })
        end,
        ft = "markdown",
        desc = "Rendered preview in a split",
      },
      { "<leader>mr", "<cmd>RenderMarkdown buf_toggle<cr>", ft = "markdown", desc = "Toggle rendering in this buffer" },
    },
    opts = {
      enabled = false, -- the buffer you edit stays plain text
      -- the preview copy (a nofile buffer) renders in every mode, also while you
      -- type in insert mode
      overrides = {
        buftype = {
          nofile = { render_modes = true },
        },
      },
      heading = {
        width = "block",
        left_pad = 1,
        right_pad = 4,
        border = true,
        sign = false,
      },
      code = {
        width = "block",
        left_pad = 2,
        right_pad = 4,
        min_width = 60,
        border = "thick",
        sign = false,
      },
      pipe_table = { preset = "round" },
      dash = { width = 80 },
      bullet = { right_pad = 1 },
    },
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
