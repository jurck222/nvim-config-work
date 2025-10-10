-- lua/custom/plugins/lsp.lua
return {
  {
    "williamboman/mason-lspconfig.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "denols", "ts_ls" })
      return opts
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts = opts or {}
      opts.servers = opts.servers or {}

      local util = require("lspconfig.util")
      local uv = vim.loop

      local function path_exists(p) return p and uv.fs_stat(p) ~= nil end
      local function find_up(fname, name)
        return util.search_ancestors(fname, function(path)
          local cand = util.path.join(path, name)
          if path_exists(cand) then return path end
        end)
      end

      -- allow Deno *only* inside these folder names (adjust if you add more)
      local DENO_ALLOWED_DIRS = { "supabase" }
      local function is_allowed_deno_dir(root)
        if not root then return false end
        for _, seg in ipairs(DENO_ALLOWED_DIRS) do
          if root:match("/" .. seg .. "(/?)$") or root:match("/" .. seg .. "/") then
            return true
          end
        end
        return false
      end

      local function deno_root(fname)
        local root = find_up(fname, "deno.json") or find_up(fname, "deno.jsonc")
        if not root then return nil end
        -- Prefer Node if a package.json sits in the same dir
        if path_exists(util.path.join(root, "package.json")) then return nil end
        -- Only allow under supabase/
        if not is_allowed_deno_dir(root) then return nil end
        return root
      end

      local function node_root(fname)
        return find_up(fname, "package.json")
            or find_up(fname, "tsconfig.json")
            or find_up(fname, "jsconfig.json")
      end

      opts.servers.denols = {
        root_dir = function(fname) return deno_root(fname) end,
        single_file_support = false,
        init_options = { lint = true, unstable = true },
        filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact", "json" },
      }

      opts.servers.ts_ls = {
        root_dir = function(fname)
          -- hard block if this file lives under an allowed Deno root
          if deno_root(fname) then return nil end
          return node_root(fname)
        end,
        single_file_support = false,
        filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact" },
      }

      -- final safety: if the wrong one attaches, stop it
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspDenoNodeGuard", { clear = true }),
        callback = function(args)
          local bufnr = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then return end
          local fname = vim.api.nvim_buf_get_name(bufnr)
          local is_deno = deno_root(fname) ~= nil
          if is_deno and client.name == "ts_ls" then client.stop() end
          if (not is_deno) and client.name == "denols" then client.stop() end
        end,
      })

      return opts
    end,
  },
}
