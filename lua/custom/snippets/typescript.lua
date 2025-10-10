-- lua/custom/snippets/typescript.lua
local ls  = require("luasnip")
local s,t,i = ls.snippet, ls.text_node, ls.insert_node
local f   = ls.function_node
local fmt = require("luasnip.extras.fmt").fmt

-- helpers
local function base_without_ext() return vim.fn.expand("%:t:r") end
local function strip_suffix(name, suffix) return (name:gsub("%." .. suffix .. "$", "")) end
local function pascalcase(s)
  s = s:gsub("[^%w]+", " ")
  local out = {}
  for w in s:gmatch("%w+") do table.insert(out, (w:sub(1,1):upper() .. w:sub(2):lower())) end
  return table.concat(out, "")
end
local function downcase(s) return s:lower() end
local function repo_name_pascal()    return pascalcase(strip_suffix(base_without_ext(), "repository")) end
local function service_name_pascal() return pascalcase(strip_suffix(base_without_ext(), "service")) end
local function handler_name_pascal() return pascalcase(strip_suffix(base_without_ext(), "handler")) end
local function handler_name_down()   return downcase(strip_suffix(base_without_ext(), "handler")) end

ls.add_snippets("typescript", {
  s("repo-template", fmt([[
import {{ DrizzleClient, DrizzleTransaction }} from "@db/index.ts";
import {{ RepositoryError }} from "@util/errors.ts";

export interface I{}Repository {{
  {}
}}

export class {}Repository implements I{}Repository {{
  constructor(private db: DrizzleClient) {{}}

  private getClient(
    tx?: DrizzleTransaction,
  ): DrizzleClient | DrizzleTransaction {{
    return tx || this.db;
  }}
}}
]], { f(repo_name_pascal), i(1, "// define repository functions here"), f(repo_name_pascal), f(repo_name_pascal) })),

  s("service-template", fmt([[
export interface I{}Service {{
  {}
}}

export class {}Service implements I{}Service {{
  constructor() {{
    {}
  }}
}}
]], {
    f(service_name_pascal),
    i(1, "// define service functions here"),
    f(service_name_pascal),
    f(service_name_pascal),
    i(2, "// inject dependencies here"),
  })),

  s("handler-template", fmt([[
import {{ AppEnv }} from "@app/types/app.ts";
import {{ validateJWT }} from "@middleware/auth-verification.ts";
import {{ Hono }} from "hono";

const functionName = "{}";

export const create{}Handler = () => {{
  const app = new Hono<AppEnv>().basePath(functionName);

  app.use("/*", validateJWT);

  return app;
}};
]], { f(handler_name_down), f(handler_name_pascal) })),
})
