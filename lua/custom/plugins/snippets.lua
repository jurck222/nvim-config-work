-- lua/custom/plugins/snippets.lua
return {
  {
    "L3MON4D3/LuaSnip",
    event = "InsertEnter",
    dependencies = { "rafamadriz/friendly-snippets" }, -- optional, gives you a big base set
    opts = {
      history = true,
      delete_check_events = "TextChanged",
    },
    config = function(_, opts)
      local ls = require("luasnip")
      ls.setup(opts)

      -- load our lua snippets folder
      local snippet_paths = { vim.fn.stdpath("config") .. "/lua/custom/snippets" }
      require("luasnip.loaders.from_lua").load({ paths = snippet_paths })

      -- extend TSX to also use TS snippets
      ls.filetype_extend("typescriptreact", { "typescript" })

      -- hot-reload snippets when you save any file in that folder
      vim.api.nvim_create_autocmd("BufWritePost", {
        pattern = "*/lua/custom/snippets/*.lua",
        callback = function()
          require("luasnip.loaders.from_lua").lazy_load({ paths = snippet_paths })
          vim.notify("LuaSnip: snippets reloaded", vim.log.levels.INFO)
        end,
      })

      -- friendly-snippets (json) lazy loader
      require("luasnip.loaders.from_vscode").lazy_load()

      -- keymaps: <C-j>/<C-k> jump, <C-l> cycle choices
      local map = vim.keymap.set
      map({ "i", "s" }, "<C-j>", function()
        if ls.expand_or_jumpable() then ls.expand_or_jump() end
      end, { desc = "Snippet expand/jump" })

      map({ "i", "s" }, "<C-k>", function()
        if ls.jumpable(-1) then ls.jump(-1) end
      end, { desc = "Snippet jump back" })

      map({ "i", "s" }, "<C-l>", function()
        if ls.choice_active() then ls.change_choice(1) end
      end, { desc = "Snippet next choice" })
    end,
  },
}
