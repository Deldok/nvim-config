local M = {}

local env = require("plugins.python.env")

-----------------------------------------------------------------------
-- CONFIGURATION
-----------------------------------------------------------------------
M.DEBUG_MODE = true
M.RUN_ON_SAVE = true
M.STRIP_ANSI = true
M.SHOW_STDERR_IN_OUTPUT = true
M.AUTO_SCROLL = true
M.CLEAR_BEFORE_RUN = true
M.RUNNER_TABS = false           -- <<< Geändert: Kein Tab mehr
M.CLOSE_AERIAL_ON_RUN = true    -- <<< NEU: Aerial beim Run schließen

-- Wird gesetzt, wenn ein Job läuft
M.active_job = nil

-----------------------------------------------------------------------
-- HIGHLIGHTS (Tokyonight)
-----------------------------------------------------------------------
vim.api.nvim_set_hl(0, "RunnerWinbar",  { fg = "#c0caf5", bg = "#586072", bold = true })
vim.api.nvim_set_hl(0, "RunnerDebug",   { fg = "#7aa2f7" })
vim.api.nvim_set_hl(0, "RunnerError",   { fg = "#f7768e", bold = true })
vim.api.nvim_set_hl(0, "RunnerOutput",  { fg = "#c0caf5" })
vim.api.nvim_set_hl(0, "RunnerSuccess", { fg = "#9ece6a", bold = true })

-----------------------------------------------------------------------
-- UTILS
-----------------------------------------------------------------------
local function strip_ansi(s)
  if not s then return nil end
  s = s:gsub("\27%[[0-9;]*m", "")
  s = s:gsub("\r", "")
  return s
end

local function dbg(buf, msg)
  if not M.DEBUG_MODE then return end
  local ts = os.date("%H:%M:%S")
  local line = string.format(" [%s] %s", ts, msg)
  local row = vim.api.nvim_buf_line_count(buf)
  vim.api.nvim_buf_set_lines(buf, -1, -1, false, { line })
  vim.api.nvim_buf_add_highlight(buf, -1, "RunnerDebug", row, 0, -1)
end

-----------------------------------------------------------------------
-- TRACEBACK PARSER
-----------------------------------------------------------------------
local function parse_errors(lines)
  local qf = {}
  local last = nil

  for _, line in ipairs(lines) do
    local file, lnum = line:match('File "(.+)", line (%d+)')
    if file and lnum then
      last = {
        filename = file,
        lnum = tonumber(lnum),
        col = 1,
        text = line,
        type = "E",
      }
      table.insert(qf, last)
    end

    if last and (line:match("Error") or line:match("Exception")) then
      last.text = last.text .. " → " .. line
    end
  end

  return qf
end

-----------------------------------------------------------------------
-- ERROR CLICK HANDLER
-----------------------------------------------------------------------
local function make_error_clickable(buf, row, file, lnum, source_win)
  vim.api.nvim_buf_add_highlight(buf, -1, "RunnerError", row, 0, -1)

  local function jump()
    if vim.api.nvim_win_is_valid(source_win) then
      vim.api.nvim_set_current_win(source_win)
    end
    vim.cmd("edit " .. file)
    vim.api.nvim_win_set_cursor(0, { tonumber(lnum), 0 })
  end

  vim.keymap.set("n", "<CR>", jump, { buffer = buf, silent = true })
  vim.keymap.set("n", "<LeftMouse>", jump, { buffer = buf, silent = true })
end

-----------------------------------------------------------------------
-- AERIAL: Schließen falls offen
-----------------------------------------------------------------------
local function close_aerial()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "aerial" then
      pcall(vim.api.nvim_win_close, win, true)
      return true
    end
  end
  return false
end

-----------------------------------------------------------------------
-- OUTPUT WINDOW: Immer unter Source Code
-----------------------------------------------------------------------
local function create_output_window(filename, source_win)
  -- Stelle sicher, dass wir im Source-Window sind
  if vim.api.nvim_win_is_valid(source_win) then
    vim.api.nvim_set_current_win(source_win)
  end

  -- Split unten unter dem aktuellen Window
  vim.cmd("botright split")
  
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_height(win, math.floor(vim.o.lines * 0.38))

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(win, buf)

  vim.api.nvim_win_set_option(
    win,
    "winbar",
    "%#RunnerWinbar#  OUTPUT: " .. filename .. "  "
  )

  vim.api.nvim_win_set_option(win, "number", false)
  vim.api.nvim_win_set_option(win, "relativenumber", false)
  vim.api.nvim_win_set_option(win, "wrap", false)
  vim.api.nvim_win_set_option(win, "cursorline", false)
  vim.api.nvim_win_set_option(win, "signcolumn", "no")

  vim.treesitter.stop(buf)

  return buf, win
end

-----------------------------------------------------------------------
-- RUNNER
-----------------------------------------------------------------------
function M.run()

  -----------------------------------------------------
  -- Nur Python-Dateien
  -----------------------------------------------------
  if vim.bo.filetype ~= "python" then
    vim.notify("Keine Python-Datei!", vim.log.levels.ERROR)
    return
  end

  -----------------------------------------------------
  -- Aerial schließen beim Run
  -----------------------------------------------------
  if M.CLOSE_AERIAL_ON_RUN then
    close_aerial()
  end

  -----------------------------------------------------
  -- QuickFix schließen (nur auf Anforderung öffnen)
  -----------------------------------------------------
  vim.cmd("cclose")

  -----------------------------------------------------
  -- Aktiven Job abbrechen (Hot Reload)
  -----------------------------------------------------
  if M.active_job then
    vim.fn.jobstop(M.active_job)
    M.active_job = nil
  end

  -----------------------------------------------------
  -- Source-Fenster merken
  -----------------------------------------------------
  local source_win = vim.api.nvim_get_current_win()
  local source_buf = vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(source_buf)
  local filename = vim.fn.fnamemodify(file, ":t")
  local cwd = vim.fn.getcwd()

  if file == "" then
    vim.notify("Bitte zuerst speichern!", vim.log.levels.ERROR)
    return
  end

  -----------------------------------------------------
  -- OUTPUT WINDOW: Direkt unter Source Code
  -----------------------------------------------------
  local out_buf, out_win = create_output_window(filename, source_win)

  if M.CLEAR_BEFORE_RUN then
    vim.api.nvim_buf_set_lines(out_buf, 0, -1, false, {})
  end

  -----------------------------------------------------
  -- Pfade
  -----------------------------------------------------
  local rel = vim.fn.fnamemodify(file, ":.")
  if rel:sub(1, #cwd) == cwd then
    rel = file:sub(#cwd + 2)
  end

  local interpreter = env.detect_python()
  local cmd = interpreter .. " " .. rel

  dbg(out_buf, "CMD: " .. cmd)

  local stderr_lines = {}

  -----------------------------------------------------
  -- JOB START
  -----------------------------------------------------
  local job = vim.fn.jobstart(cmd, {
    stdout_buffered = true,
    stderr_buffered = true,
    pty = false,

    on_stdout = function(_, data)
      if not data then return end
      for _, line in ipairs(data) do
        line = strip_ansi(line)
        local row = vim.api.nvim_buf_line_count(out_buf)

        vim.api.nvim_buf_set_lines(out_buf, -1, -1, false, { line })
        vim.api.nvim_buf_add_highlight(out_buf, -1, "RunnerOutput", row, 0, -1)

        if M.AUTO_SCROLL then
          vim.api.nvim_win_set_cursor(out_win, { row, 0 })
        end
      end
    end,

    on_stderr = function(_, data)
      if not data then return end

      for _, line in ipairs(data) do
        table.insert(stderr_lines, line)

        line = strip_ansi(line)
        local row = vim.api.nvim_buf_line_count(out_buf)

        vim.api.nvim_buf_set_lines(out_buf, -1, -1, false, { line })
        vim.api.nvim_buf_add_highlight(out_buf, -1, "RunnerError", row, 0, -1)

        local f, l = line:match('File "(.+)", line (%d+)')
        if f and l then
          make_error_clickable(out_buf, row, f, tonumber(l), source_win)
        end
      end
    end,

    on_exit = function(_, code)
      dbg(out_buf, "Exit Code: " .. code)

      local qf = parse_errors(stderr_lines)
      if #qf > 0 then
        vim.fn.setqflist(qf, "r")
        -- QuickFix wird NICHT automatisch geöffnet
        -- Nutzer kann mit F6 oder <leader>9c öffnen
      end
      
      M.active_job = nil
    end,
  })

  M.active_job = job
  
  -----------------------------------------------------
  -- Zurück zum Source-Window
  -----------------------------------------------------
  vim.schedule(function()
    if vim.api.nvim_win_is_valid(source_win) then
      vim.api.nvim_set_current_win(source_win)
    end
  end)
end

-----------------------------------------------------------------------
-- KEYBINDS
-----------------------------------------------------------------------
vim.keymap.set("n", "<leader>9q", function()
  vim.api.nvim_win_close(0, true)
end, { desc = "Output schließen" })

vim.keymap.set("n", "<leader>9c", function()
  vim.cmd("vert copen 25")
end, { desc = "QuickFix öffnen" })

-----------------------------------------------------------------------
-- AUTO-RUN ON SAVE
-----------------------------------------------------------------------
if M.RUN_ON_SAVE then
  vim.api.nvim_create_autocmd("BufWritePost", {
    pattern = "*.py",
    callback = function()
      M.run()
    end,
  })
end
return M
