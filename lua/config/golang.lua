-- Quick access to Go docs and to the source of the standard library / dependencies.
local M = {}

-- Directory to run `go` in: the current file's folder (so go.mod / go.work apply)
local function go_cwd()
  local dir = vim.fn.expand("%:p:h")
  return (dir ~= "" and vim.fn.isdirectory(dir) == 1) and dir or vim.fn.getcwd()
end

local function go_lines(args, cwd)
  local res = vim.system(vim.list_extend({ "go" }, args), { cwd = cwd, text = true }):wait()
  return res.code == 0 and vim.split(res.stdout, "\n", { trimempty = true }) or nil, res.stderr
end

-- `pkg.Symbol` under the cursor, e.g. "http.Get" in `resp, err := http.Get(url)`
local function symbol_under_cursor()
  local line, col = vim.api.nvim_get_current_line(), vim.fn.col(".")
  local s, e = col, col
  while s > 1 and line:sub(s - 1, s - 1):match("[%w_%.]") do
    s = s - 1
  end
  while e <= #line and line:sub(e, e):match("[%w_%.]") do
    e = e + 1
  end
  return (line:sub(s, e - 1):gsub("^%.+", ""):gsub("%.+$", ""))
end

local function show_float(title, lines)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "go"
  local width = math.min(100, vim.o.columns - 6)
  local height = math.min(#lines, math.floor(vim.o.lines * 0.8))
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = math.max(height, 1),
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " " .. title .. " ",
    title_pos = "center",
  })
  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, "<cmd>close<cr>", { buffer = buf, nowait = true })
  end
end

-- `go doc` for a package or symbol (prefilled with the one under the cursor)
function M.doc()
  local cwd = go_cwd()
  vim.ui.input({ prompt = "go doc (pkg, pkg.Symbol, pkg.Type.Method)", default = symbol_under_cursor() }, function(q)
    if not q or vim.trim(q) == "" then
      return
    end
    q = vim.trim(q)
    -- a bare package ("net/http", "json") shows everything, a symbol just itself
    local args = q:find("%.") and { "doc", q } or { "doc", "-all", q }
    local lines, err = go_lines(args, cwd)
    if not lines then
      vim.notify("go doc " .. q .. ":\n" .. vim.trim(err or ""), vim.log.levels.WARN)
      return
    end
    show_float("go doc " .. q, lines)
  end)
end

-- Pick a stdlib package or a dependency module, then browse its files.
-- <CR> = find files in it, <C-g> = live grep in it.
function M.browse_source()
  local cwd = go_cwd()
  local dirs, items = {}, {}
  local mods = go_lines({ "list", "-m", "-f", "{{.Path}}\t{{.Dir}}", "all" }, cwd) or {}
  local std = go_lines({ "list", "-f", "{{.ImportPath}}\t{{.Dir}}", "std" }, cwd) or {}
  local function add(line, tag)
    local name, dir = line:match("^(.-)\t(.+)$")
    if name and dir ~= "" and not name:match("internal") and not name:match("^vendor/") then
      local label = name .. "  " .. tag
      dirs[label] = dir
      table.insert(items, label)
    end
  end
  for _, l in ipairs(mods) do
    add(l, "[module]")
  end
  for _, l in ipairs(std) do
    add(l, "[std]")
  end
  if #items == 0 then
    vim.notify("No Go packages found (not inside a Go module?)", vim.log.levels.WARN)
    return
  end
  local fzf = require("fzf-lua")
  local function with_dir(fn)
    return function(selected)
      local dir = selected[1] and dirs[selected[1]]
      if dir then
        fn({ cwd = dir })
      end
    end
  end
  fzf.fzf_exec(items, {
    prompt = "Go source> ",
    winopts = { title = " Go stdlib & dependencies  <CR> files  <C-g> grep " },
    actions = {
      ["default"] = with_dir(fzf.files),
      ["ctrl-g"] = with_dir(fzf.live_grep),
    },
  })
end

return M
