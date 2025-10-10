-- lua/custom/plugins/format.lua
return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = function()
      local util = require("lspconfig.util")
      local uv = vim.loop

      local function path_exists(p) return p and uv.fs_stat(p) ~= nil end

      -- Accepts buffer number OR filepath; returns absolute filepath.
      local function as_path(buf_or_path)
        if type(buf_or_path) == "number" then
          local name = vim.api.nvim_buf_get_name(buf_or_path)
          if name and name ~= "" then return vim.fn.fnamemodify(name, ":p") end
          return vim.fn.expand("%:p")
        elseif type(buf_or_path) == "string" then
          return vim.fn.fnamemodify(buf_or_path, ":p")
        else
          return vim.fn.expand("%:p")
        end
      end

      local function find_up(start_path, name)
        return util.search_ancestors(start_path, function(path)
          local cand = util.path.join(path, name)
          if path_exists(cand) then return path end
        end)
      end

      -- Treat a directory as *Node* if it has package.json, even if deno.json exists too.
      local function deno_root(buf_or_path)
        local p = as_path(buf_or_path)
        local root = find_up(p, "deno.json") or find_up(p, "deno.jsonc")
        if not root then return nil end
        if path_exists(util.path.join(root, "package.json")) then return nil end
        return root
      end

      local function in_deno_root(buf_or_path)
        return deno_root(buf_or_path) ~= nil
      end

      return {
        notify_on_error = false,

        -- Use LSP if it can format; otherwise use the formatters below.
        format_on_save = function()
          return { lsp_fallback = true, timeout_ms = 2000 }
        end,

        -- Put deno_fmt first; conditions will decide which actually runs.
        formatters_by_ft = {
          javascript        = { "deno_fmt", "prettierd", "prettier", "biome", "eslint_d" },
          javascriptreact   = { "deno_fmt", "prettierd", "prettier", "biome", "eslint_d" },
          typescript        = { "deno_fmt", "prettierd", "prettier", "biome", "eslint_d" },
          typescriptreact   = { "deno_fmt", "prettierd", "prettier", "biome", "eslint_d" },
          json              = { "deno_fmt", "prettierd", "prettier", "biome" },
          jsonc             = { "deno_fmt", "prettierd", "prettier", "biome" },
          css               = { "prettierd", "prettier" },
          html              = { "prettierd", "prettier" },
          markdown          = { "prettierd", "prettier" },
          ["*"]             = {},
        },

        -- Conditions: Deno in Deno roots; Node tools elsewhere.
        formatters = {
          deno_fmt = {
            command = "deno",
            args = { "fmt", "-" },
            stdin = true,
            condition = function(ctx) return in_deno_root(ctx.buf) end,
          },
          prettierd = {
            condition = function(ctx) return not in_deno_root(ctx.buf) end,
          },
          prettier = {
            condition = function(ctx) return not in_deno_root(ctx.buf) end,
          },
          biome = {
            condition = function(ctx) return not in_deno_root(ctx.buf) end,
          },
          eslint_d = {
            condition = function(ctx) return not in_deno_root(ctx.buf) end,
          },
        },
      }
    end,

    config = function(_, opts)
      require("conform").setup(opts)
      -- keep a simple, single BufWritePre hook
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("ConformFormatOnSave", { clear = true }),
        callback = function(args)
          require("conform").format({ bufnr = args.buf })
        end,
      })
    end,
  },
}
