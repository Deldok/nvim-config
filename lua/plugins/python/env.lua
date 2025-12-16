local M = {}

-------------------------------------------------------------------
-- Hilfsfunktionen: existiert Datei oder Verzeichnis?
-------------------------------------------------------------------
local function exists(path)
  return vim.fn.filereadable(path) == 1
end

local function exists_dir(path)
  return vim.fn.isdirectory(path) == 1
end

-------------------------------------------------------------------
-- UV-First Python Detection
-------------------------------------------------------------------
function M.detect_python()
  local cwd = vim.fn.getcwd()

  -------------------------------------------------------------------
  -- 1) UV Projekt -> nutze "uv run"
  -------------------------------------------------------------------
  if exists(cwd .. "/uv.lock") then
    return "uv run"
    -- return "uv python"

  end

  -------------------------------------------------------------------
  -- 2) Lokale virtuelle Umgebung (.venv)
  -------------------------------------------------------------------
  if exists_dir(cwd .. "/.venv") then
    if exists(cwd .. "/.venv/bin/python3") then
      return cwd .. "/.venv/bin/python3"
    end
    if exists(cwd .. "/.venv/bin/python") then
      return cwd .. "/.venv/bin/python"
    end
  end

  -------------------------------------------------------------------
  -- 3) System Python (macOS)
  -------------------------------------------------------------------
  return "python3"
end

-------------------------------------------------------------------
-- Liefert reine Python-Umgebungs-Info für Statusline etc.
-------------------------------------------------------------------
function M.get()
  local cwd = vim.fn.getcwd()

  -- UV-Modus?
  if exists(cwd .. "/uv.lock") then
    return {
      type = "uv",
      text = "uv",
      icon = "🐍",
      badge = "🐍 uv",
    }
  end

  -- VENV-Modus?
  if exists_dir(cwd .. "/.venv") then
    return {
      type = "venv",
      text = ".venv",
      icon = "🐍",
      badge = "🐍 venv",
    }
  end

  -- Fallback
  return {
    type = "system",
    text = "python3",
    icon = "🐍",
    badge = "🐍 py3",
  }
end

-------------------------------------------------------------------
-- Badge für Statusline (von deiner status.lua aufgerufen)
-------------------------------------------------------------------
function M.get_badge()
  return M.get().badge
end

return M
