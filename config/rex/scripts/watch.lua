-- Long-running event handlers for every Rex session. The rex-watch launchd
-- agent (home-manager/programs/rex.nix) runs it as
--   rex do --all watch.lua
-- Run it the same way by hand to try a change; Ctrl-C to stop. Logs go to
-- ~/Library/Logs/rex-watch.log under launchd.
--
--   1. Labels shell panes with their directory ("ai-toolbox/").
--   2. Sends a macOS notification when a pane's program exits with an error.
--   3. Saves each session's layout for the restore_layout action (actions.lua).
--   4. Forwards Vite to a remote app that forwards a Laravel dev server.

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"
local HOME = os.getenv("HOME")

-- Where snapshots go and their format: shared with restore_layout (actions.lua).
local layouts = require("layouts")

-- Terminals report their directory as a percent-encoded file:// URL.
local function url_path(url)
  local path = url:gsub("^file://[^/]*", "")
  return (path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- Shells report their directory; a pane running a plain command may not, so
-- fall back to its process's.
local function block_cwd(session_id, block_id)
  local args = { session_id = session_id, block_id = block_id }
  local r = rex.block.call(TERMINAL, "pwd", args)
  if r and r.pwd and r.pwd ~= "" then return url_path(r.pwd) end
  local p = rex.block.call(TERMINAL, "process", args)
  local proc = p and (p.foreground or p.child)
  return proc and proc.cwd
end

local function find_block(session_id, block_id)
  local r = rex.session.list_blocks{ session_id = session_id }
  for _, b in ipairs(r and r.blocks or {}) do
    if b.block_id == block_id then return b end
  end
end

local function notify(title, text)
  rex.exec({
    "osascript",
    "-e", "on run argv",
    "-e", "display notification (item 2 of argv) with title (item 1 of argv)",
    "-e", "end run",
    title, text,
  }, { timeout = 5 })
end

-- 3. Layout snapshots --------------------------------------------------------

-- Turn a view layout node into the layout table new_window takes. Panes come
-- back as plain shells in the same directory with the same label; whatever
-- ran in them is not restarted.
local function to_layout(session_id, node, labels)
  if node.split then
    local before = to_layout(session_id, node.split.before, labels)
    local after = to_layout(session_id, node.split.after, labels)
    if not before or not after then return before or after end
    return { split = {
      direction = node.split.direction,
      ratio     = node.split.ratio,
      before    = before,
      after     = after,
    } }
  end
  if node.block_id then
    return { block = {
      flavor  = SHELL,
      label   = labels[node.block_id],
      options = { cwd = block_cwd(session_id, node.block_id) },
    } }
  end
end

local function snapshot(session_id)
  local view = rex.session.view{ session_id = session_id }
  -- A session being torn down has no windows; keep its last good snapshot.
  if not view or not view.label or #(view.windows or {}) == 0 then return end

  local windows = {}
  for _, w in ipairs(view.windows) do
    for _, layer in ipairs(w.layers or {}) do
      if layer.kind == "tiled" and layer.layout then
        local labels = {}
        for _, b in ipairs(layer.blocks or {}) do labels[b.block_id] = b.label end
        local layout = to_layout(session_id, layer.layout, labels)
        if layout then
          -- Skip Rex's generated "Window 1a2b3c4d" names.
          local label = w.label
          if label and label:match("^Window %x+$") then label = nil end
          windows[#windows + 1] = { label = label, layout = layout }
        end
      end
    end
  end
  if #windows == 0 then return end

  layouts.save(view.label, windows)
end

-- Layout changes arrive in bursts; save once things settle.
local pending = {}
local function schedule_snapshot(session_id)
  if pending[session_id] then pending[session_id]:cancel() end
  pending[session_id] = rex.after(2, function()
    pending[session_id] = nil
    snapshot(session_id)
  end)
end

rex.on("session_view_changed", function(ctx, ev)
  schedule_snapshot(ctx.session_id)
end)

-- 1. Directory labels --------------------------------------------------------

-- Only relabel panes still on the default "shell" label or on one this
-- script set (it ends in "/"), so labels that people and skills choose stay.
local function auto_labeled(label)
  return label == nil or label == "" or label == "shell" or label:sub(-1) == "/"
end

rex.on("terminal.pwd_changed", function(ctx, ev)
  schedule_snapshot(ctx.session_id)

  local b = find_block(ctx.session_id, ctx.block_id)
  if not b or not auto_labeled(b.label) then return end
  local path = url_path(ev.pwd)
  local name = path == HOME and "~" or path:match("([^/]+)/?$") or "/"
  if name .. "/" ~= b.label then
    rex.session.set_block_label{ block_id = ctx.block_id, label = name .. "/" }
  end
end)

-- 2. Crash notifications -----------------------------------------------------

-- Ctrl-C (130), SIGTERM (143), and signal deaths (-1) are someone stopping
-- the program on purpose, not a crash.
local QUIET_EXITS = { [0] = true, [130] = true, [143] = true, [-1] = true }
local last_notified = {}

rex.on("terminal.child_exited", function(ctx, ev)
  if QUIET_EXITS[ev.exit_code] then return end
  local now = os.time()
  if last_notified[ctx.block_id] and now - last_notified[ctx.block_id] < 30 then return end
  last_notified[ctx.block_id] = now

  local view = rex.session.view{}
  local b = find_block(ctx.session_id, ctx.block_id)
  notify(
    "Rex: " .. ((view and view.label) or "session"),
    string.format("%s exited %d", (b and b.label) or "A pane", ev.exit_code))
end)

-- 4. Vite alongside a Laravel forward ----------------------------------------

-- A remote app that opens a localhost link forwards that one port, but a
-- Laravel page then loads its assets from Vite's port, which nothing opens.
-- When a remote app forwards a port held by a pane serving a Laravel app,
-- have the same app forward that pane's Vite ports too. `artisan dev` hands
-- over to a process runner, so the app is known by the artisan file in a
-- server's directory, not by a process name. Only the app can listen on its
-- own device, and opening a localhost URL is what makes it do so, so this
-- opens a browser tab on Vite's page there. The app is opened again
-- afterwards so it ends up in front, loaded now that its assets resolve;
-- only the port is known, so that is its root and not the link first opened.
local TUNNEL = "com.superlogical.tunnel"
local opened = {}

local function target_port(target)
  local host, port = (target or ""):match("^(.-):(%d+)$")
  if host == "localhost" or host == "127.0.0.1" then return tonumber(port) end
end

-- The device a remote client connects from. The desktop apps hold each
-- forward on a connection of its own, which offers no actions, so a forward's
-- owner has to be matched to the app window on the same device.
local function device_of(c)
  local p = c.principal
  if not p or p.transport == "unix" then return nil end
  return p.node or (p.remote_addr or ""):match("^(.*):%d+$") or c.client_id
end

-- The owner's device, and that device's app connections, busiest first: the
-- window is attached to every session and a forward's connection to one.
local function remote_apps_beside(owner)
  local r = rex.call("client.list")
  local clients = r and r.clients or {}
  local device, by_id = nil, {}
  for _, c in ipairs(clients) do
    by_id[c.client_id] = device_of(c)
    if c.client_id == owner then device = by_id[owner] end
  end
  local apps = {}
  if device then
    for _, c in ipairs(clients) do
      if by_id[c.client_id] == device and c.info and c.info.kind == "app" then
        apps[#apps + 1] = c
      end
    end
    table.sort(apps, function(a, b) return #(a.session_ids or {}) > #(b.session_ids or {}) end)
  end
  return device, apps, by_id
end

-- Ask the device to open a URL, trying each of its connections until one
-- that offers the action answers.
local function open_on(apps, url)
  for _, c in ipairs(apps) do
    local res = rex.call("client.perform", {
      client_id = c.client_id, action = "client.url.open", args = { url = url },
    })
    if res then return true end
  end
  return false
end

local function is_laravel_dir(dir)
  local f = dir and io.open(dir .. "/artisan")
  if f then f:close() return true end
  return false
end

-- The Vite ports of the Laravel pane that holds `port`, if there is one.
local function vite_ports_beside(session_id, blocks, port)
  for _, b in ipairs(blocks) do
    if b.creator_name == TERMINAL then
      local r = rex.block.call(TERMINAL, "ports", { session_id = session_id, block_id = b.block_id })
      local script = {}
      local laravel = false
      for _, p in ipairs(r and r.processes or {}) do
        script[p.pid] = p.script or ""
        if is_laravel_dir(p.cwd) then laravel = true end
      end
      local holds, vite = false, {}
      for _, p in ipairs(r and r.ports or {}) do
        if p.port == port then holds = true end
        if (script[p.pid] or ""):match("/vite/bin/vite%.js$") then vite[p.port] = true end
      end
      if holds and laravel then return vite end
    end
  end
  return {}
end

rex.on("block_owner_changed", function(ctx, ev)
  if ev.reason ~= "create" or not ev.owner then return end
  local sid = ctx.session_id
  local info = rex.block.call(TUNNEL, "info", { session_id = sid, block_id = ev.block_id })
  local port = info and info.flavor == "dial" and target_port(info.target)
  if not port then return end
  local device, apps, device_by_client = remote_apps_beside(ev.owner)
  if not device or #apps == 0 then return end

  local r = rex.session.list_blocks{ session_id = sid }
  local blocks = r and r.blocks or {}
  local wanted = vite_ports_beside(sid, blocks, port)
  if not next(wanted) then return end

  -- Skip what this device already forwards, including the forward handled here.
  for _, b in ipairs(blocks) do
    if b.creator_name == TUNNEL then
      local t = rex.block.call(TUNNEL, "info", { session_id = sid, block_id = b.block_id })
      if t and device_by_client[t.last_owner] == device then
        wanted[target_port(t.target) or 0] = nil
      end
    end
  end

  local host = info.target:match("^(.-):%d+$")
  local forwarded = false
  for p in pairs(wanted) do
    -- Two forwards made together would otherwise each open Vite.
    local key = device .. ":" .. p
    if not opened[key] or os.time() - opened[key] > 30 then
      opened[key] = os.time()
      if open_on(apps, "http://" .. host .. ":" .. p .. "/") then forwarded = true end
    end
  end
  if forwarded then open_on(apps, "http://" .. host .. ":" .. port .. "/") end
end)
