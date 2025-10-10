-- lua/custom/plugins/ui.lua
return {
  {
    "nvim-tree/nvim-web-devicons",
    lazy = false,  -- ensure it loads early for all UIs
    opts = {
      override = {
        -- Typescript / TSX
        ts   = { icon = "󰛦", color = "#3178c6", name = "Ts" },
        tsx  = { icon = "󰛦", color = "#3178c6", name = "Tsx" },
        -- Javascript / JSX
        js   = { icon = "󰌞", color = "#f7df1e", name = "Js" },
        jsx  = { icon = "󰌞", color = "#f7df1e", name = "Jsx" },
        -- Deno
        deno = { icon = "󰬴", color = "#699f64", name = "Deno" },
        -- Configs / JSON / TOML / YAML
        ["tsconfig.json"] = { icon = "", color = "#3178c6", name = "TsConfig" },
        json  = { icon = "", color = "#cbcb41", name = "Json" },
        jsonc = { icon = "", color = "#cbcb41", name = "Jsonc" },
        toml  = { icon = "", color = "#9c4221", name = "Toml" },
        yml   = { icon = "", color = "#6b8e23", name = "Yaml" },
        yaml  = { icon = "", color = "#6b8e23", name = "Yaml" },
        -- Markdown / SQL / HTML / CSS
        md   = { icon = "", color = "#6f42c1", name = "Md" },
        sql  = { icon = "", color = "#d0bf41", name = "Sql" },
        html = { icon = "", color = "#e34c26", name = "Html" },
        css  = { icon = "", color = "#563d7c", name = "Css" },
        -- Locks
        ["package-lock.json"] = { icon = "", color = "#ce9178", name = "NpmLock" },
        ["deno.lock"]         = { icon = "", color = "#699f64", name = "DenoLock" },
      },
      -- enable default icons for everything else
      default = true,
    },
    config = function(_, opts)
      require("nvim-web-devicons").setup(opts)
    end,
  },
}
