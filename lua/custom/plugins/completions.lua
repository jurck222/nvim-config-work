-- lua/custom/plugins/completion.lua
return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts = opts or {}

      -- ensure something is selected in the list so <CR> confirms
      opts.completion = vim.tbl_deep_extend("force", opts.completion or {}, {
        list = { selection = { preselect = true } },
      })

      -- map <CR> to "accept" when popup is visible, otherwise fallback to normal Enter
      opts.keymap = vim.tbl_deep_extend("force", opts.keymap or {}, {
        ["<CR>"] = { "accept", "fallback" },
      })

      return opts
    end,
  },
}
