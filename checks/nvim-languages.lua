-- Verifies the Neovim language manifest (config/nvim/lua/custom/languages.lua)
-- against the PATH it runs on. Run by the `nvim-languages` flake check with
-- the home-manager profile's bin/ on PATH:
--
--   nvim --headless --clean -l checks/nvim-languages.lua <config/nvim>
--
-- It also runs directly against your live profile, which is the quick loop
-- while editing the manifest.
--
-- Fails (exit 1) when:
--   - a language references a tool that `tools` doesn't declare;
--   - a declared tool is referenced by no language;
--   - a `from = "nix"` tool (for this OS) isn't executable on PATH;
--   - a formatted or linted filetype has no parser in any language;
--   - a language with tooling installs no parser;
--   - any .lua file under the config doesn't parse.

local config_dir = assert(arg[1], "usage: nvim -l nvim-languages.lua <config/nvim dir>")
local manifest_path = config_dir .. "/lua/custom/languages.lua"
local os_name = vim.uv.os_uname().sysname == "Darwin" and "darwin" or "linux"

local errors = {}
local function fail(fmt, ...)
  table.insert(errors, fmt:format(...))
end

-- Every Lua file parses. Catches a broken config before it ships, since
-- nothing else in the build loads these files.
for name, kind in vim.fs.dir(config_dir, { depth = math.huge }) do
  if kind == "file" and name:match("%.lua$") then
    local _, err = loadfile(config_dir .. "/" .. name)
    if err then
      fail("syntax: %s", err)
    end
  end
end

local ok, m = pcall(dofile, manifest_path)
if not ok then
  io.stderr:write("could not load " .. manifest_path .. ":\n" .. tostring(m) .. "\n")
  os.exit(1)
end

-- The manifest's own invariants (e.g. a filetype formatted by two languages)
-- are asserts inside these.
for _, fn in ipairs({ "parsers", "servers", "formatters_by_ft", "linters_by_ft" }) do
  local fn_ok, err = pcall(m[fn])
  if not fn_ok then
    fail("%s(): %s", fn, err)
  end
end

local parsers = {}
for _, p in ipairs(m.parsers()) do
  parsers[p] = true
end

-- kind in `tools` -> how a language refers to it.
local kinds = { servers = "list", formatters = "by_ft", linters = "by_ft", adapters = "list" }
local referenced = { servers = {}, formatters = {}, linters = {}, adapters = {} }

local language_names = vim.tbl_keys(m.languages)
table.sort(language_names)

for _, lang_name in ipairs(language_names) do
  local lang = m.languages[lang_name]
  local has_tooling = false

  for kind, shape in pairs(kinds) do
    local field = lang[kind]
    if field then
      has_tooling = true
      local function ref(name)
        referenced[kind][name] = true
        if not m.tools[kind][name] then
          fail("%s: %s %q is not declared in tools.%s", lang_name, kind, name, kind)
        end
      end
      if shape == "list" then
        for _, name in ipairs(field) do
          ref(name)
        end
      else
        for ft, names in pairs(field) do
          for _, name in ipairs(names) do
            ref(name)
          end
          local parser = m.parser_for_filetype[ft] or ft
          if not parsers[parser] then
            fail("%s: filetype %q needs parser %q, which no language installs", lang_name, ft, parser)
          end
        end
      end
    end
  end

  if has_tooling and #(lang.parsers or {}) == 0 then
    fail("%s: has tooling but installs no treesitter parser", lang_name)
  end
end

local checked, skipped = 0, 0
for kind in pairs(kinds) do
  local names = vim.tbl_keys(m.tools[kind])
  table.sort(names)
  for _, name in ipairs(names) do
    local tool = m.tools[kind][name]
    if not referenced[kind][name] then
      fail("tools.%s.%s is declared but no language uses it", kind, name)
    end
    if tool.from ~= "nix" and tool.from ~= "project" then
      fail("tools.%s.%s: `from` must be \"nix\" or \"project\", got %s", kind, name, vim.inspect(tool.from))
    elseif tool.from == "project" or (tool.os and tool.os ~= os_name) then
      skipped = skipped + 1
    elseif vim.fn.executable(tool.bin) ~= 1 then
      fail("tools.%s.%s: %q is not on PATH (add its package in home-manager)", kind, name, tool.bin)
    else
      checked = checked + 1
    end
  end
end

if #errors > 0 then
  io.stderr:write(("nvim-languages: %d problem(s)\n"):format(#errors))
  for _, e in ipairs(errors) do
    io.stderr:write("  - " .. e .. "\n")
  end
  os.exit(1)
end

print(("nvim-languages: ok (%d languages, %d parsers, %d binaries resolved, %d project/other-OS skipped)"):format(
  #language_names, vim.tbl_count(parsers), checked, skipped
))
