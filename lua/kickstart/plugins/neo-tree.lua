return {
  "nvim-neo-tree/neo-tree.nvim",
  version = "*",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- icons
    "MunifTanjim/nui.nvim",
  },
  lazy = false,
  keys = {
    -- keep your backslash mapping
    { "\\", ":Neotree reveal<CR>", desc = "NeoTree reveal", silent = true },

    -- add leader mappings (nice muscle memory)
    {
      "<leader>e",
      function()
        require("neo-tree.command").execute({ reveal = true, toggle = true })
      end,
      desc = "Explorer NeoTree (reveal file)",
    },
    {
      "<leader>fe",
      function()
        require("neo-tree.command").execute({ toggle = true, dir = vim.loop.cwd() })
      end,
      desc = "Explorer NeoTree (cwd)",
    },
  },
  opts = {
    close_if_last_window = true,
    popup_border_style = "rounded",
    sources = { "filesystem", "buffers", "git_status" },
    filesystem = {
      bind_to_cwd = true,
      follow_current_file = { enabled = true },
      hijack_netrw_behavior = "open_default",
      filtered_items = { hide_dotfiles = false, hide_gitignored = false },
      window = {
        position = "left",
        width = 32,
        mappings = {
          ["\\"] = "close_window", -- your close-on-backslash inside the tree
          ["<space>"] = "none",    -- keep Space free for which-key/leader
        },
      },
    },
  },
}
