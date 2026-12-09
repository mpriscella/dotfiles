-- The language manifest: what each language needs from the editor, in one
-- place. treesitter.lua, lsp.lua, autoformat.lua, lint.lua and dap.lua read
-- their lists from here instead of keeping their own, so adding a language is
-- one entry below plus, if a binary is new, a package in Nix.
--
-- This file is pure data: no plugin requires, no side effects. That keeps it
-- loadable by `nvim --headless --clean`, which is how the `nvim-languages`
-- flake check (scripts/check-languages.lua) verifies it against the PATH Nix
-- builds:
--   - every tool a language references is declared in `tools`;
--   - every tool with `from = "nix"` resolves to an executable;
--   - every formatted or linted filetype has a treesitter parser installed.
--
-- Tool sources (`from`):
--   "nix"     — installed by home-manager; the check requires it on PATH.
--   "project" — supplied per project (a flake via direnv, or vendor/bin), so
--               it may legitimately be absent globally. Not checked.
-- `os = "darwin"` limits a tool to macOS (checked only there).

local M = {}

-- Every external program the editor runs, keyed by the name the consuming
-- plugin uses: vim.lsp config names for servers, conform names for
-- formatters, nvim-lint names for linters, nvim-dap adapter names for
-- adapters. `bin` is the executable that name runs.
M.tools = {
  servers = {
    bashls = { bin = "bash-language-server", from = "nix" },
    emmet_language_server = { bin = "emmet-language-server", from = "nix" },
    -- Shells out to the `go` toolchain (packaged in home.nix).
    gopls = { bin = "gopls", from = "nix" },
    -- Runs yaml-language-server as a child process for schema validation.
    helm_ls = { bin = "helm_ls", from = "nix" },
    laravel_lsp = { bin = "laravel-lsp", from = "nix" },
    lua_ls = { bin = "lua-language-server", from = "nix" },
    nixd = { bin = "nixd", from = "nix" },
    phpactor = { bin = "phpactor", from = "nix" },
    pylsp = { bin = "pylsp", from = "nix" },
    -- Each Rust project's flake provides it (via direnv) so it stays matched
    -- to that project's rustc.
    rust_analyzer = { bin = "rust-analyzer", from = "project" },
    -- Pulls in Swift, which doesn't build on x86_64-linux (see darwin.nix).
    sourcekit = { bin = "sourcekit-lsp", from = "nix", os = "darwin" },
    tailwindcss = { bin = "tailwindcss-language-server", from = "nix" },
    terraformls = { bin = "terraform-ls", from = "nix" },
    tflint = { bin = "tflint", from = "nix" },
    ts_ls = { bin = "typescript-language-server", from = "nix" },
    vue_ls = { bin = "vue-language-server", from = "nix" },
    yamlls = { bin = "yaml-language-server", from = "nix" },
    zls = { bin = "zls", from = "nix" },
  },
  formatters = {
    alejandra = { bin = "alejandra", from = "nix" },
    ["blade-formatter"] = { bin = "blade-formatter", from = "nix" },
    ["lua-language-server"] = { bin = "lua-language-server", from = "nix" },
    mago_format = { bin = "mago", from = "nix" },
    -- Only projects that ship Pint have it, in vendor/bin.
    pint = { bin = "pint", from = "project" },
    prettierd = { bin = "prettierd", from = "nix" },
    -- Global stable rustfmt (rust.nix); a project flake overrides it on PATH.
    rustfmt = { bin = "rustfmt", from = "nix" },
    terraform_fmt = { bin = "terraform", from = "nix" },
  },
  linters = {
    mago_lint = { bin = "mago", from = "nix" },
    markdownlint = { bin = "markdownlint", from = "nix" },
  },
  adapters = {
    -- Ships with pkgs.lldb (home.nix).
    lldb = { bin = "lldb-dap", from = "nix" },
    -- A home-manager wrapper around vscode-php-debug (php.nix).
    php = { bin = "php-debug-adapter", from = "nix" },
  },
}

-- Filetypes whose treesitter parser has a different name. Registered at
-- runtime by treesitter.lua, and used by the check to find each filetype's
-- parser. Filetypes not listed here use the parser of the same name.
M.parser_for_filetype = {
  javascriptreact = "javascript",
  jsonc = "json",
  ["terraform-vars"] = "terraform",
  typescriptreact = "tsx",
  -- Set by helm-ls.nvim on a chart's values.yaml.
  ["yaml.helm-values"] = "yaml",
}

-- One entry per language. Fields (all optional):
--   parsers    treesitter parsers to install
--   servers    names from tools.servers to enable
--   formatters { [filetype] = { names from tools.formatters } }, merged into
--              conform's formatters_by_ft. With more than one name, the first
--              available wins (conform's stop_after_first).
--   linters    { [filetype] = { names from tools.linters } }
--   adapters   names from tools.adapters that dap.lua configures for it
M.languages = {
  bash = {
    parsers = { "bash" },
    servers = { "bashls" },
  },
  blade = {
    parsers = { "blade" },
    formatters = { blade = { "blade-formatter" } },
  },
  css = {
    parsers = { "css", "scss" },
    formatters = { css = { "prettierd" }, scss = { "prettierd" } },
  },
  go = {
    parsers = { "go", "gomod", "gosum" },
    servers = { "gopls" },
  },
  helm = {
    -- `gotmpl` covers Go templates outside a chart (helmfile.gotmpl, `helm
    -- template` scratch files); `helm` is the chart dialect of the same
    -- grammar and injects yaml between the actions.
    parsers = { "helm", "gotmpl" },
    servers = { "helm_ls" },
  },
  html = {
    parsers = { "html" },
    -- emmet: HTML/Tailwind abbreviation expansion in html, blade, vue, jsx.
    servers = { "emmet_language_server", "tailwindcss" },
    formatters = { html = { "prettierd" } },
  },
  javascript = {
    parsers = { "javascript", "typescript", "tsx" },
    servers = { "ts_ls" },
    formatters = {
      javascript = { "prettierd" },
      javascriptreact = { "prettierd" },
      typescript = { "prettierd" },
      typescriptreact = { "prettierd" },
    },
  },
  json = {
    parsers = { "json" },
    formatters = { json = { "prettierd" }, jsonc = { "prettierd" } },
  },
  lua = {
    parsers = { "lua", "luadoc" },
    servers = { "lua_ls" },
    formatters = { lua = { "lua-language-server" } },
  },
  markdown = {
    parsers = { "markdown", "markdown_inline" },
    formatters = { markdown = { "prettierd" } },
    linters = { markdown = { "markdownlint" } },
  },
  nix = {
    parsers = { "nix" },
    servers = { "nixd" },
    formatters = { nix = { "alejandra" } },
  },
  php = {
    parsers = { "php" },
    servers = { "phpactor", "laravel_lsp" },
    -- Pint and Mago disagree structurally (Mago re-prints chains, ternaries,
    -- and argument lists; Pint preserves layout), so projects that ship Pint
    -- format with it to avoid drift from the repo style. conform only finds
    -- pint in the project's vendor/bin, so elsewhere it falls through to mago.
    formatters = { php = { "pint", "mago_format" } },
    -- mago_guard and phpstan also run, on their own triggers (see lint.lua).
    linters = { php = { "mago_lint" } },
    adapters = { "php" },
  },
  python = {
    parsers = { "python" },
    servers = { "pylsp" },
  },
  rust = {
    parsers = { "rust" },
    servers = { "rust_analyzer" },
    formatters = { rust = { "rustfmt" } },
    adapters = { "lldb" },
  },
  swift = {
    parsers = { "swift" },
    servers = { "sourcekit" },
  },
  terraform = {
    -- `hcl` covers Terragrunt/Packer/Nomad `.hcl`; `terraform` only claims
    -- .tf/.tfvars. tflint runs as a second server: terraform-ls checks
    -- syntax and schema, tflint provider-specific rules (invalid instance
    -- types, deprecated syntax, naming). tflint applies plugin rules only
    -- where the project ships a `.tflint.hcl` and has run `tflint --init`.
    parsers = { "terraform", "hcl" },
    servers = { "terraformls", "tflint" },
    -- `terraform fmt` through conform rather than terraform-ls, to keep one
    -- format-on-save path (and :FormatDisable) across filetypes.
    formatters = { terraform = { "terraform_fmt" }, ["terraform-vars"] = { "terraform_fmt" } },
  },
  vue = {
    parsers = { "vue" },
    servers = { "vue_ls" },
    formatters = { vue = { "prettierd" } },
  },
  yaml = {
    parsers = { "yaml" },
    servers = { "yamlls" },
    formatters = { yaml = { "prettierd" }, ["yaml.helm-values"] = { "prettierd" } },
  },
  zig = {
    parsers = { "zig" },
    servers = { "zls" },
    adapters = { "lldb" },
  },
  -- Parsers for highlighting and injections only, with no tooling attached.
  editor = {
    parsers = { "c", "diff", "fish", "http", "query", "regex", "vim", "vimdoc" },
  },
}

-- Sorted language names, so derived lists come out in a stable order.
local function names()
  local out = vim.tbl_keys(M.languages)
  table.sort(out)
  return out
end

-- Every parser any language needs, deduplicated.
function M.parsers()
  local seen, out = {}, {}
  for _, name in ipairs(names()) do
    for _, parser in ipairs(M.languages[name].parsers or {}) do
      if not seen[parser] then
        seen[parser] = true
        table.insert(out, parser)
      end
    end
  end
  return out
end

-- Every server any language enables, deduplicated.
function M.servers()
  local seen, out = {}, {}
  for _, name in ipairs(names()) do
    for _, server in ipairs(M.languages[name].servers or {}) do
      if not seen[server] then
        seen[server] = true
        table.insert(out, server)
      end
    end
  end
  return out
end

-- Merge one per-filetype field (`formatters` or `linters`) across languages.
local function by_filetype(field)
  local out = {}
  for _, name in ipairs(names()) do
    for ft, list in pairs(M.languages[name][field] or {}) do
      assert(out[ft] == nil, ("filetype %q has %s in two languages"):format(ft, field))
      out[ft] = vim.deepcopy(list)
    end
  end
  return out
end

-- conform's formatters_by_ft.
function M.formatters_by_ft()
  local out = by_filetype("formatters")
  for _, list in pairs(out) do
    if #list > 1 then
      list.stop_after_first = true
    end
  end
  return out
end

-- nvim-lint's linters_by_ft.
function M.linters_by_ft()
  return by_filetype("linters")
end

-- The executable an adapter runs, for dap.lua.
function M.adapter_bin(name)
  return assert(M.tools.adapters[name], "undeclared dap adapter " .. name).bin
end

return M
