-- Paneru config, ported from niri (github.com/debanjan97/configuration, niri/config.kdl).
-- Hot-reloaded on save.

-- niri's Mod is Caps Lock. macOS has no such modifier, so every bind is made
-- for each entry here. "ralt" = Right Option. "rctrl" = Right Control, which is
-- what Caps Lock sends once remapped: the com.debanjan.capslock-mod login agent
-- (capslock-mod.plist in the configuration repo) does that with hidutil.
local MODS = { "ralt", "rctrl" }

paneru.setup {
  options = {
    focus_follows_mouse = true,
    mouse_follows_focus = true,
    -- layout { preset-column-widths; default-column-width; center-focused-column "never" }
    preset_column_widths = { 0.33333, 0.5, 0.66667 },
    preset_stack_heights = { 0.33333, 0.5, 0.66667 },
    auto_center = false,
    window_resize_step = 0.1,          -- Mod+Minus / Mod+Equal are 10% in niri
    animation_speed = 12.0,
    -- niri workspaces: dynamic, vertical, always one empty at the bottom
    create_virtual_workspace_automatically = true,
    reap_empty_workspaces = true,
    virtual_workspace_animations = true,
  },

  -- gaps 16: 8 around the screen + 8 around every window (see windows.all)
  padding = { top = 8, bottom = 8, left = 8, right = 8 },

  swipe = {
    continuous = false,                -- strip stops at the first/last column
    scroll = {
      modifier = MODS[1],              -- Mod+wheel slides columns
      vertical_modifier = "shift",     -- Mod+Shift+wheel switches workspaces
    },
    -- niri uses 3-finger swipes and a 4-finger overview. Left off because macOS
    -- uses those for Spaces and Mission Control here. To turn on, disable them in
    -- System Settings > Trackpad > More Gestures, then uncomment:
    -- gesture = { fingers_count = 3, overview_fingers = 4 },
  },

  decorations = {
    -- focus-ring { width 4; active-color "#7fc8ff" }
    active = { border = { enabled = true, color = "#7fc8ff", width = 4.0 } },
    tab_indicator = { active_color = "#7fc8ff", inactive_color = "#505050" },
  },

  windows = {
    all = { title = ".*", width = 0.5, horizontal_padding = 8, vertical_padding = 8 },
    pip = { title = "^Picture.in.Picture$", floating = true },
  },
}

-- Bind `keys` (e.g. "ctrl - h", or just "h") under every Mod.
local function bind(keys, handler)
  for _, mod in ipairs(MODS) do
    local chord
    if keys:find(" %- ") then
      chord = mod .. " + " .. keys
    else
      chord = mod .. " - " .. keys
    end
    paneru.bind(chord, handler)
  end
end

local function spawn(cmd)
  return function() os.execute(cmd .. " >/dev/null 2>&1 &") end
end

-- Number of windows in the focused window's column.
local function column_size(ws, id)
  for _, column in ipairs(ws:columns()) do
    for _, window in ipairs(column) do
      if window == id then return #column end
    end
  end
  return 1
end

-- consume-or-expel-window-left / -right
local function consume_or_expel(neighbour)
  return function(ws)
    local id = ws:focused()
    if not id then return end
    if column_size(ws, id) > 1 then return ws:unstack(id) end
    local target = ws[neighbour](ws, id)
    if target then return ws:stack(id, target) end
  end
end

-- Programs
bind("t", spawn("open -na Ghostty"))
bind("q", spawn([[osascript -e 'tell application "System Events" to tell (first process whose frontmost is true) to click (first button of (first window whose value of attribute "AXMain" is true) whose subrole is "AXCloseButton")']]))
bind("o", "overview")

-- Focus
bind("h", "window focus west")
bind("leftarrow", "window focus west")
bind("l", "window focus east")
bind("rightarrow", "window focus east")
bind("j", "window focus south")
bind("downarrow", "window focus south")
bind("k", "window focus north")
bind("uparrow", "window focus north")
bind("home", "window focus first")
bind("end", "window focus last")

-- Move column / window
bind("ctrl - h", "window swap west")
bind("ctrl - leftarrow", "window swap west")
bind("ctrl - l", "window swap east")
bind("ctrl - rightarrow", "window swap east")
bind("ctrl - j", "window swap south")
bind("ctrl - downarrow", "window swap south")
bind("ctrl - k", "window swap north")
bind("ctrl - uparrow", "window swap north")
bind("ctrl - home", "window swap first")
bind("ctrl - end", "window swap last")

-- Monitors (Paneru only knows "next display")
for _, key in ipairs { "h", "j", "k", "l", "leftarrow", "downarrow", "uparrow", "rightarrow" } do
  bind("shift - " .. key, "mouse nextdisplay")
  bind("shift + ctrl - " .. key, "window nextdisplay")
end

-- Workspaces (Paneru virtual workspaces)
bind("u", "window virtual south")
bind("pagedown", "window virtual south")
bind("i", "window virtual north")
bind("pageup", "window virtual north")
bind("ctrl - u", "window virtualmove south")
bind("ctrl - pagedown", "window virtualmove south")
bind("ctrl - i", "window virtualmove north")
bind("ctrl - pageup", "window virtualmove north")
for n = 1, 9 do
  bind(tostring(n), "window virtualnum " .. n)
  bind("ctrl - " .. n, "window virtualmovenum " .. n)
end

-- Columns
bind("leftbracket", consume_or_expel("west"))
bind("rightbracket", consume_or_expel("east"))
bind("comma", "window consume")
bind("period", "window expel")
bind("w", "window tabbeddisplay")

-- Sizes
bind("r", "window resize")
bind("shift - r", "window shrink")
bind("ctrl + shift - r", "window vertical resize")
bind("ctrl - r", "window equalize")
bind("f", "window fullwidth")
bind("c", "window center")
bind("minus", "window step shrink")
bind("equal", "window step grow")
bind("shift - minus", "window vertical step shrink")
bind("shift - equal", "window vertical step grow")

-- Floating
bind("v", "window manage")
bind("shift - v", function(ws)
  local id = ws:focused()
  local window = id and ws:window(id)
  if window and window.floating then
    paneru.run("window focus managed")
  else
    paneru.run("window focus unmanaged")
  end
end)

bind("shift - e", "quit")
