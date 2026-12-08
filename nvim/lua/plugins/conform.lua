-- Use biome in projects with biome.json, otherwise prettier
local web = { "biome", "prettier", stop_after_first = true }

return {
  -- 1. フォーマッタの実行管理 (Conform)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" }, -- 保存前に実行
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },

        astro = { "prettier" },
        javascript = web,
        typescript = web,
        javascriptreact = web,
        typescriptreact = web,
        html = { "prettier" },
        css = web,
        json = web,
        jsonc = web,
      },
      formatters = {
        -- Skip biome when no biome.json is found (falls back to prettier)
        biome = { require_cwd = true },
      },
      -- 保存時に自動で整形する設定
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback", -- Prettierがない場合はLSPで整形
      },
    },
  }
}
