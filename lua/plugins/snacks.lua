-- snacks.lua – Notification Einstellungen für AstroNvim
return {
  "folke/snacks.nvim",
  opts = {
    notifier = {
      timeout = 8000,      -- Meldungen bleiben 8 Sekunden stehen
      max_width = 60,
      max_height = 10,
      top_down = false,    -- neue Meldungen unten anzeigen
    },
  },
}
