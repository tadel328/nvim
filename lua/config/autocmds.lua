vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight on yank",
  callback = function()
    vim.hl.on_yank()
  end,
})

-- 4-space indent for languages that conventionally use 4
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "python", "rust", "c", "cpp" },
  callback = function()
    vim.bo.shiftwidth = 4
    vim.bo.tabstop = 4
  end,
})

-- Go uses real tabs
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "go", "gomod" },
  callback = function()
    vim.bo.expandtab = false
    vim.bo.shiftwidth = 4
    vim.bo.tabstop = 4
  end,
})

-- PDF, images, video, audio: open them with the system app (evince, image viewer,
-- VLC, ...) instead of showing binary garbage in a buffer
local external_exts = {
  "pdf",
  "png", "jpg", "jpeg", "gif", "webp", "bmp", "ico", "tiff",
  "mp4", "mkv", "webm", "mov", "avi",
  "mp3", "wav", "flac", "ogg",
}
local patterns = {}
for _, ext in ipairs(external_exts) do
  table.insert(patterns, "*." .. ext)
  table.insert(patterns, "*." .. ext:upper())
end
vim.api.nvim_create_autocmd("BufReadCmd", {
  desc = "Open media files with the system app",
  pattern = patterns,
  callback = function(ev)
    local path = vim.fn.fnamemodify(ev.file, ":p")
    vim.ui.open(path)
    vim.notify("Opened externally: " .. vim.fn.fnamemodify(path, ":~:."))
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end
      -- go back to the previous buffer, then drop the empty placeholder
      if vim.api.nvim_get_current_buf() == ev.buf and vim.fn.bufnr("#") > 0 and vim.fn.bufnr("#") ~= ev.buf then
        vim.cmd("silent! buffer #")
      end
      pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
    end)
  end,
})
