local wezterm = require("wezterm")
local mux = wezterm.mux

local home = wezterm.home_dir

local M = {}

-- ------------------------------------------------------------
-- Project definitions
-- Each project gets a workspace with a predefined pane layout:
--   - Main pane (left): editor
--   - Right pane: dev server
--   - Bottom-left pane: git / tests / sidecar
-- Add your own projects here.
-- ------------------------------------------------------------

M.projects = {
  -- Add your own projects here.  Each one becomes a workspace launchable
  -- from the project picker (LEADER + p) with a predefined pane layout.
  --
  -- myapp = {
  --   label = "My App",                  -- shown in the picker
  --   workspace = "myapp",                -- workspace name
  --   cwd = home .. "/code/myapp",        -- where to start
  --   editor = { "nvim", "." },           -- main pane command
  --   server = { "pnpm", "dev" },         -- right pane command
  --   sidecar = { "git", "status" },      -- bottom pane command
  -- },
}

-- ------------------------------------------------------------
-- Helpers
-- ------------------------------------------------------------

local function basename(path)
  return path:match("([^/]+)$") or path
end

function M.workspace_exists(name)
  for _, ws in ipairs(mux.get_workspace_names()) do
    if ws == name then
      return true
    end
  end
  return false
end

function M.switch_or_create(name, cwd)
  if not M.workspace_exists(name) then
    mux.spawn_window({
      workspace = name,
      cwd = cwd or home,
    })
  end
  mux.set_active_workspace(name)
end

function M.launch_project_layout(project)
  local cd_cmd = "cd " .. project.cwd .. "\n"

  local _tab, pane, _window = mux.spawn_window({
    workspace = project.workspace,
    cwd = project.cwd,
  })

  -- Main pane: editor
  pane:send_text(cd_cmd)
  if project.editor then
    pane:send_text(table.concat(project.editor, " ") .. "\n")
  end

  -- Bottom left pane: dev server
  local bottom = pane:split({
    direction = "Bottom",
    size = 0.5,
    cwd = project.cwd,
  })
  bottom:send_text(cd_cmd)
  if project.server then
    bottom:send_text(table.concat(project.server, " ") .. "\n")
  end

  -- Bottom-right pane: sidecar
  local bottom_right = bottom:split({
    direction = "Right",
    size = 0.5,
    cwd = project.cwd,
  })
  bottom_right:send_text(cd_cmd)
  if project.sidecar then
    bottom_right:send_text(table.concat(project.sidecar, " ") .. "\n")
  end

  mux.set_active_workspace(project.workspace)
end

function M.project_choices()
  local choices = {}
  for id, p in pairs(M.projects) do
    table.insert(choices, {
      id = id,
      label = string.format("%s  —  %s", p.label, p.cwd),
    })
  end
  table.sort(choices, function(a, b)
    return a.label < b.label
  end)
  return choices
end

function M.basename(path)
  return basename(path)
end

-- ------------------------------------------------------------
-- Config
-- ------------------------------------------------------------

function M.apply(config)
  config.default_workspace = "main"

  config.launch_menu = {
    { label = "Zsh", args = { "/bin/zsh", "-l" } },
    { label = "Bash", args = { "/bin/bash", "-l" } },
    { label = "Config", cwd = home .. "/.config" },
  }
end

return M
