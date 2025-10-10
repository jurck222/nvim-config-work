-- lua/custom/keymaps.lua
-- runs on VeryLazy; safe to require() anytime

local map = vim.keymap.set

-- small helpers
local function tb(fn)
  local ok, t = pcall(require, "telescope.builtin")
  return ok and t[fn] or function() vim.notify("telescope not available", vim.log.levels.WARN) end
end

local function gs(fn, ...)
  local ok, g = pcall(require, "gitsigns")
  if ok and g[fn] then g[fn](...) end
end

-- ───────────────────────────────── LSP ─────────────────────────────────
map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename Symbol" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Goto Definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Goto Declaration" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "Goto Implementation" })
map("n", "gr", function()
  local ok = pcall(require, "telescope")
  if ok then tb("lsp_references")() else vim.lsp.buf.references() end
end, { desc = "References" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover" })
map("n", "<leader>cf", function() vim.lsp.buf.format({ async = true }) end, { desc = "Format Buffer" })

-- ─────────────────────────────── Diagnostics ───────────────────────────
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next Diagnostic" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev Diagnostic" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "<leader>cq", function()
  local ok, trouble = pcall(require, "trouble")
  if ok then trouble.toggle("workspace_diagnostics") else vim.diagnostic.setqflist() end
end, { desc = "Diagnostics List" })

-- Telescope-powered LSP pickers
map("n", "<leader>cs", tb("lsp_document_symbols"),  { desc = "Symbols (buffer)" })
map("n", "<leader>cS", tb("lsp_workspace_symbols"), { desc = "Symbols (workspace)" })
map("n", "<leader>cD", tb("diagnostics"),           { desc = "Diagnostics (picker)" })

-- ───────────────────────────────── Git ──────────────────────────────────
map("n", "]c", function() gs("next_hunk") end, { desc = "Next Hunk" })
map("n", "[c", function() gs("prev_hunk") end, { desc = "Prev Hunk" })
map("n", "<leader>gs", tb("git_status"),           { desc = "Git Status" })
map("n", "<leader>gb", function() gs("blame_line", { full = true }) end, { desc = "Blame Line" })
map("n", "<leader>gp", function() gs("preview_hunk") end, { desc = "Preview Hunk" })
map("n", "<leader>gr", function() gs("reset_hunk") end,   { desc = "Reset Hunk" })
map("n", "<leader>ga", function() gs("stage_hunk") end,   { desc = "Stage Hunk" })
-- extra telescope git goodies
map("n", "<leader>gc", tb("git_commits"),  { desc = "Git Commits" })
map("n", "<leader>gC", tb("git_bcommits"), { desc = "Git Commits (buffer)" })

-- ─────────────────────────────── Telescope ──────────────────────────────
map("n", "<leader>ff", tb("find_files"),   { desc = "Find Files" })
map("n", "<leader>fg", tb("live_grep"),    { desc = "Live Grep" })
map("n", "<leader>fb", tb("buffers"),      { desc = "Buffers" })
map("n", "<leader>fh", tb("help_tags"),    { desc = "Help Tags" })
map("n", "<leader>fo", tb("oldfiles"),     { desc = "Recent Files" })
map("n", "<leader>fm", tb("marks"),        { desc = "Marks" })
map("n", "<leader>fr", tb("resume"),       { desc = "Resume Last Picker" })
map("n", "<leader>fs", tb("grep_string"),  { desc = "Search Word Under Cursor" })
map("n", "<leader>fd", tb("diagnostics"),  { desc = "Diagnostics (Telescope)" })

-- ──────────────────────────────── Tests ────────────────────────────────
map("n", "<leader>tn", function() local ok, n = pcall(require, "neotest"); if ok then n.run.run() end end,
  { desc = "Test Nearest" })
map("n", "<leader>tN", function() local ok, n = pcall(require, "neotest"); if ok then n.run.run(vim.fn.expand("%")) end end,
  { desc = "Test File" })
map("n", "<leader>ts", function() local ok, n = pcall(require, "neotest"); if ok then n.summary.toggle() end end,
  { desc = "Test Summary" })
map("n", "<leader>to", function() local ok, n = pcall(require, "neotest"); if ok then n.output.open({ enter = true }) end end,
  { desc = "Test Output" })

-- ───────────────────────────────── DAP ──────────────────────────────────
map("n", "<F5>",  function() local ok, d = pcall(require, "dap"); if ok then d.continue() end end,         { desc = "DAP Continue" })
map("n", "<F9>",  function() local ok, d = pcall(require, "dap"); if ok then d.toggle_breakpoint() end end, { desc = "DAP Toggle BP" })
map("n", "<F10>", function() local ok, d = pcall(require, "dap"); if ok then d.step_over() end end,         { desc = "DAP Step Over" })
map("n", "<F11>", function() local ok, d = pcall(require, "dap"); if ok then d.step_into() end end,         { desc = "DAP Step Into" })
map("n", "<S-F11>", function() local ok, d = pcall(require, "dap"); if ok then d.step_out() end end,        { desc = "DAP Step Out" })

-- ───────────────────────────── Windows & Buffers ────────────────────────
map("n", "<C-h>", "<C-w>h", { desc = "Win Left" })
map("n", "<C-j>", "<C-w>j", { desc = "Win Down" })
map("n", "<C-k>", "<C-w>k", { desc = "Win Up" })
map("n", "<C-l>", "<C-w>l", { desc = "Win Right" })
map("n", "<A-Left>",  "<cmd>vertical resize -2<cr>", { desc = "Resize ←" })
map("n", "<A-Right>", "<cmd>vertical resize +2<cr>", { desc = "Resize →" })
map("n", "<A-Up>",    "<cmd>resize +2<cr>",          { desc = "Resize ↑" })
map("n", "<A-Down>",  "<cmd>resize -2<cr>",          { desc = "Resize ↓" })
map("n", "<leader>bn", "<cmd>bnext<cr>",     { desc = "Next Buffer" })
map("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>",   { desc = "Delete Buffer" })

-- ─────────────────────────────── Quick toggles ──────────────────────────
map("n", "<leader>ui", function()
  local ih = vim.lsp.inlay_hint
  if type(ih) == "table" and ih.enable then ih.enable(not ih.is_enabled()) end
end, { desc = "Toggle Inlay Hints" })
map("n", "<leader>un", "<cmd>set invnumber invrelativenumber<cr>", { desc = "Toggle Line Numbers" })
map("n", "<leader>uw", "<cmd>set invwrap<cr>",                      { desc = "Toggle Wrap" })

-- ───────────────────────────────── Terminal ─────────────────────────────
map("n", "<leader>tt", "<cmd>split | terminal<cr>", { desc = "Terminal Split" })
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Terminal Normal" })

-- ─────────────────────────── Visual paste (keep reg) ────────────────────
map("x", "p", [["_dP]], { desc = "Paste (no yank)" })
