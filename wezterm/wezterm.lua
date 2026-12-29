-- WezTerm config bootstrap (local, on the internal disk).
--
-- Why this exists: the real config lives in the Knowhere vault on the external
-- AOS volume:
--   /Volumes/AOS/Knowhere/Personal/Projects-Personal/Active/Phoenix/wezterm/wezterm.lua
-- If WezTerm starts before that volume is mounted (this machine restores it
-- ~80s after boot), a direct symlink makes WezTerm silently fall back to its
-- built-in defaults: herdr's alt+enter prefix dies (ALT+Enter defaults to
-- ToggleFullScreen) and every custom binding disappears until Cmd+R.
--
-- So: load the vault config (path from vault-path.lua) when it is available and refresh the cache; fall
-- back to the cache when it is not; fall back to a minimal config if both are
-- missing. Edit the vault file as usual -- the cache refreshes on next load.
-- Caveat: WezTerm watches *this* file, so vault-config edits need Cmd+R (or a
-- touch of this file) to be picked up.

local wezterm = require("wezterm")

local HOME = os.getenv("HOME") or wezterm.home_dir
local CACHE = HOME .. "/.config/wezterm/config.cache.lua"

-- The real config lives in a vault outside this repo, at a machine-specific
-- path that is not published here. ~/.config/wezterm/vault-path.lua holds it
-- and simply returns the absolute path:
--   return "/path/to/vault/wezterm/wezterm.lua"
local VAULT
do
  local ok, ret = pcall(dofile, HOME .. "/.config/wezterm/vault-path.lua")
  if ok and type(ret) == "string" and ret ~= "" then
    VAULT = ret
  end
end

local function load_config(path)
  local chunk, err = loadfile(path)
  if not chunk then
    return nil, err
  end
  local ok, cfg = pcall(chunk)
  if not ok then
    return nil, cfg
  end
  if type(cfg) ~= "table" then
    return nil, "config did not return a table"
  end
  return cfg
end

local function refresh_cache()
  if not VAULT then
    return
  end
  local src = io.open(VAULT, "r")
  if not src then
    return
  end
  local data = src:read("*a")
  src:close()
  local dst = io.open(CACHE, "w")
  if dst then
    dst:write(data)
    dst:close()
  end
end

local cfg, err = nil, "no vault-path.lua"
if VAULT then
  cfg, err = load_config(VAULT)
  if cfg then
    refresh_cache()
    return cfg
  end
end

wezterm.log_error("wezterm: vault config unavailable (" .. tostring(err) .. "); using cache")

cfg, err = load_config(CACHE)
if cfg then
  return cfg
end

wezterm.log_error("wezterm: cache unavailable (" .. tostring(err) .. "); using minimal fallback")

return {
  leader = { key = "Enter", mods = "CTRL", timeout_milliseconds = 1500 },
  keys = {
    { key = "Enter", mods = "ALT", action = wezterm.action.DisableDefaultAssignment },
  },
}
