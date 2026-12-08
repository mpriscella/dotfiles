-- Session layout snapshots. scripts/watch.lua saves one per session as its
-- layout changes; the restore_layout action (actions.lua) rebuilds a session
-- from it. Both require this module, so where snapshots live and what they
-- hold are decided here and nowhere else:
--   watch.lua    require("layouts")          -- package.path: the script's directory
--   actions.lua  require("scripts.layouts")  -- package.path: ~/.config/rex

local M = {}

local DIR = os.getenv("HOME") .. "/.local/state/rex/layouts"

local function path(session_label)
  return DIR .. "/" .. session_label:gsub("[^%w._-]", "_") .. ".json"
end

local dir_ready = false

-- windows: a list of { label = string?, layout = <rex layout> }. Written to a
-- temp file and renamed, so a reader never sees half a snapshot.
function M.save(session_label, windows)
  if not dir_ready then
    rex.exec({ "mkdir", "-p", DIR })
    dir_ready = true
  end
  local text = rex.json.encode({
    session  = session_label,
    saved_at = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    windows  = windows,
  }, { indent = true })
  local p = path(session_label)
  local f = io.open(p .. ".tmp", "w")
  if not f then return end
  f:write(text)
  f:close()
  os.rename(p .. ".tmp", p)
end

-- Returns the snapshot ({ session, saved_at, windows }), or nil and an error.
function M.load(session_label)
  local f = io.open(path(session_label))
  if not f then return nil, "no saved layout for " .. session_label end
  local snap, err = rex.json.decode(f:read("*a"))
  f:close()
  return snap, err
end

return M
