local wezterm = require("wezterm")

-- Combine key-table status and clock in the right-status area.
wezterm.on("update-right-status", function(window, _pane)
	local key_table = window:active_key_table()
	local date = wezterm.strftime("%a %b %-d %H:%M ")

	local segments = {}
	if key_table then
		table.insert(segments, { Text = "TABLE: " .. key_table .. "  " })
	end
	table.insert(segments, { Text = wezterm.nerdfonts.fa_clock_o .. " " .. date })

	window:set_right_status(wezterm.format(segments))
end)

-- Optional startup layout (disabled by default).
-- Uncomment to maximize and create a bottom pane on launch.
-- wezterm.on("gui-startup", function(cmd)
--   local tab, pane, window = mux.spawn_window(cmd or {})
--   window:gui_window():maximize()
--   local _ = pane:split { direction = "Bottom", size = 0.25 }
-- end)

local config = {
	adjust_window_size_when_changing_font_size = false,
	color_scheme = "Dark Violet (base16)",
	font = wezterm.font_with_fallback({
		{
			family = "FiraCode Nerd Font",
		},
		{
			family = "Fira Code iScript",
			harfbuzz_features = {
				"cv02",
				"cv13",
				"cv14",
				"cv16",
				"cv19",
				"cv20",
				"cv22",
				"cv23",
				"cv24",
				"cv25",
				"cv26",
				"cv27",
				"cv28",
				"cv30",
				"cv31",
				"cv32",
				"ss03",
				"ss04",
				"ss05",
				"ss07",
				"ss09",
			},
		},
	}),
	font_rules = {
		{
			italic = true,
			intensity = "Normal",
			font = wezterm.font({
				family = "Fira Code iScript",
				style = "Italic",
			}),
		},
	},
	font_size = 14.0,
	scrollback_lines = 10000,

	leader = { key = "Enter", mods = "CTRL", timeout_milliseconds = 1500 },

	keys = {
		{ key = "n", mods = "ALT", action = wezterm.action.ToggleFullScreen },

		{
			key = "j",
			mods = "LEADER",
			action = wezterm.action.ActivateKeyTable({ name = "scroll_line", one_shot = false }),
		},

		-- TAB CONTROLS (CLOSE)
		-- initiate Tab movement
		{
			key = "t",
			mods = "LEADER",
			action = wezterm.action.ActivateKeyTable({ name = "tab_movement", one_shot = false }),
		},

		-- jump to tab
		{ key = "1", mods = "LEADER", action = wezterm.action({ ActivateTab = 0 }) },
		{ key = "2", mods = "LEADER", action = wezterm.action({ ActivateTab = 1 }) },
		{ key = "3", mods = "LEADER", action = wezterm.action({ ActivateTab = 2 }) },
		{ key = "4", mods = "LEADER", action = wezterm.action({ ActivateTab = 3 }) },
		{ key = "5", mods = "LEADER", action = wezterm.action({ ActivateTab = 4 }) },
		{ key = "6", mods = "LEADER", action = wezterm.action({ ActivateTab = 5 }) },
		{ key = "7", mods = "LEADER", action = wezterm.action({ ActivateTab = 6 }) },
		{ key = "8", mods = "LEADER", action = wezterm.action({ ActivateTab = 7 }) },
		{ key = "9", mods = "LEADER", action = wezterm.action({ ActivateTab = 8 }) },

		-- close tabs
		{ key = "X", mods = "LEADER", action = wezterm.action.CloseCurrentTab({ confirm = true }) },

		-- PANE CONTROLS (MAXIMIZE, NAVIGATION, RESIZE, SELECT, SPLIT, CLOSE)

		-- initiate panes resize
		{
			key = "r",
			mods = "LEADER",
			action = wezterm.action.ActivateKeyTable({ name = "resize_pane", one_shot = false }),
		},

		-- jump to tab
		{ key = "1", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 0 }) },
		{ key = "2", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 1 }) },
		{ key = "3", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 2 }) },
		{ key = "4", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 3 }) },
		{ key = "5", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 4 }) },
		{ key = "6", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 5 }) },
		{ key = "7", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 6 }) },
		{ key = "8", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 7 }) },
		{ key = "9", mods = "ALT", action = wezterm.action({ ActivatePaneByIndex = 8 }) },

		-- navigate panes
		{ key = "h", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Left") },
		{ key = "j", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Down") },
		{ key = "k", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Up") },
		{ key = "l", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Right") },

		-- select pane
		{ key = "w", mods = "LEADER", action = wezterm.action.PaneSelect({ mode = "SwapWithActive" }) },
		{ key = "w", mods = "ALT", action = wezterm.action.PaneSelect },

		-- split panes
		{ key = "|", mods = "LEADER", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
		{ key = "-", mods = "LEADER", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
		{
			key = "B",
			mods = "LEADER",
			action = wezterm.action.SplitPane({
				direction = "Down",
				size = { Percent = 50 },
			}),
		},
		{
			key = "b",
			mods = "LEADER",
			action = wezterm.action.SplitPane({
				direction = "Down",
				size = { Percent = 20 },
			}),
		},
		{
			key = "h",
			mods = "LEADER",
			action = wezterm.action.SplitPane({
				direction = "Right",
				size = { Percent = 50 },
			}),
		},
		{
			key = "t",
			mods = "LEADER",
			action = wezterm.action.SplitPane({
				direction = "Right",
				size = { Percent = 33 },
			}),
		},
		{
			key = "q",
			mods = "LEADER",
			action = wezterm.action.SplitPane({
				direction = "Right",
				size = { Percent = 25 },
			}),
		},

		-- toggle maximize pane
		{ key = "m", mods = "ALT", action = wezterm.action.TogglePaneZoomState },

		-- close panes
		{ key = "x", mods = "LEADER", action = wezterm.action.CloseCurrentPane({ confirm = true }) },
	},

	key_tables = {
		resize_pane = {
			{ key = "h", action = wezterm.action.AdjustPaneSize({ "Left", 1 }) },
			{ key = "j", action = wezterm.action.AdjustPaneSize({ "Down", 1 }) },
			{ key = "k", action = wezterm.action.AdjustPaneSize({ "Up", 1 }) },
			{ key = "l", action = wezterm.action.AdjustPaneSize({ "Right", 1 }) },
			{ key = "Escape", action = "PopKeyTable" },
		},
		scroll_line = {
			{ key = "j", action = wezterm.action.ScrollByLine(1) },
			{ key = "k", action = wezterm.action.ScrollByLine(-1) },
			{ key = "Escape", action = "PopKeyTable" },
		},
		tab_movement = {
			{ key = "h", action = wezterm.action({ ActivateTab = 0 }) },
			{ key = "j", action = wezterm.action({ ActivateTabRelative = 1 }) },
			{ key = "k", action = wezterm.action({ ActivateTabRelative = -1 }) },
			{ key = "Escape", action = "PopKeyTable" },
			{ key = "x", action = wezterm.action.CloseCurrentTab({ confirm = true }) },
		},
	},

	tab_bar_at_bottom = true,
	tab_max_width = 60,
	--term = 'wezterm',
	--use_fancy_tab_bar = false,
	--  window_background_image = '$HOME/Personal Media/Images/desktop/raven_by_z__ed_ddmeskm-fullview.jpg',
	window_background_opacity = 0.3,
	window_frame = {
		font_size = 16.0,
	},
	window_padding = {
		left = 0,
		right = 0,
		top = 0,
		bottom = 0,
	},
}

-- Use native fullscreen key on macOS; Linux stays with ALT-n ToggleFullScreen.
if wezterm.target_triple:find("apple%-darwin") then
	config.native_macos_fullscreen_mode = true
end

return config
