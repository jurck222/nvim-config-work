-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    -- extend the existing spec shipped by kickstart
    opts = function(_, opts)
      opts = opts or {}
      opts.popup_border_style = "rounded"
      opts.enable_git_status = true
      opts.enable_diagnostics = false

      -- prettier icons + compact indents
      opts.default_component_configs = {
        indent = { indent_size = 2, padding = 1, with_markers = true, highlight = "NeoTreeIndentMarker" },
        icon = {
          folder_closed = "",
          folder_open = "",
          folder_empty = "󰜌",
          default = "",
        },
        git_status = {
          symbols = {
            added = "A",
            modified = "M",
            deleted = "D",
            renamed = "R",
            untracked = "U",
            ignored = "",
            unstaged = "",
            staged = "",
            conflict = "",
          },
        },
      }

      -- filesystem behavior + hidden filtering
      opts.filesystem = vim.tbl_deep_extend("force", opts.filesystem or {}, {
        bind_to_cwd = true,
        follow_current_file = { enabled = true },
        group_empty_dirs = true,
        use_libuv_file_watcher = true,
        filtered_items = {
          hide_dotfiles = true,      -- hide .files by default
          hide_gitignored = true,    -- hide files ignored by .gitignore
          hide_by_name = { "node_modules", ".DS_Store" },
          never_show = { ".git" },
        },
        window = {
          position = "left",
          width = 34,
          mappings = {
            -- press "." or "H" inside the tree to toggle hidden files/folders
            ["."] = "toggle_hidden",
            ["H"] = "toggle_hidden",
            ["\\"] = "close_window", -- keep your close-on-backslash
          },
        },
      })

      return opts
    end,

    -- extra key (optional): reveal at cwd with Shift+E
    keys = {
      {
        "<leader>E",
        function()
          require("neo-tree.command").execute({ toggle = true, dir = vim.loop.cwd(), reveal = true })
        end,
        desc = "Explorer NeoTree (cwd, reveal)",
      },
    },
  },

  -- ensure devicons are around (pretty glyphs in the tree)
  { "nvim-tree/nvim-web-devicons", lazy = true },
}

