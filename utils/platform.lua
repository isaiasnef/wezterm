local wezterm = require("wezterm")

return {
	is_win = wezterm.target_triple:find("windows") ~= nil,
	is_linux = wezterm.target_triple:find("linux") ~= nil,
	is_mac = wezterm.target_triple:find("apple") ~= nil,
}
