-- lua/custom/plugins/c_cpp.lua
return {
  ---------------------------------------------------------------------------
  -- LSP: clangd
  ---------------------------------------------------------------------------
  {
    "williamboman/mason-lspconfig.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "clangd" })
      return opts
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts = opts or {}
      opts.servers = opts.servers or {}

      opts.servers.clangd = {
        cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=never" },
        single_file_support = false, -- prefer real project roots (compile_commands.json)
      }

      return opts
    end,
  },

  ---------------------------------------------------------------------------
  -- Treesitter: c/cpp parsers
  ---------------------------------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts = opts or {}
      opts.ensure_installed = opts.ensure_installed or {}
      for _, lang in ipairs({ "c", "cpp" }) do
        if not vim.tbl_contains(opts.ensure_installed, lang) then
          table.insert(opts.ensure_installed, lang)
        end
      end
      return opts
    end,
  },

  ---------------------------------------------------------------------------
  -- Formatting: clang-format via conform.nvim
  ---------------------------------------------------------------------------
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.formatters_by_ft = opts.formatters_by_ft or {}

      local function add(ft, fmt)
        local cur = opts.formatters_by_ft[ft]
        if type(cur) == "table" then
          table.insert(cur, 1, fmt)
        else
          opts.formatters_by_ft[ft] = { fmt }
        end
      end

      for _, ft in ipairs({ "c", "cpp", "objc", "objcpp" }) do
        add(ft, "clang_format")
      end

      -- (optional) tweak formatter if you want a specific executable or args
      -- opts.formatters = vim.tbl_deep_extend("force", opts.formatters or {}, {
      --   clang_format = { command = "clang-format", args = { "--style=file" } },
      -- })

      return opts
    end,
  },
}
