-- cinder: high-contrast grayscale theme with warm accents.
--
-- Accent roles (keep these when porting to kitty / bat / lazygit):
--   amber  focus: functions, JSX components, tag names, cursor, search, H1
--   orange literals: numbers, booleans, constants; jump: leap labels, quick-scope
--   brick  keywords (deeper rust, not bold)
--   rust   errors, deletions, TODO keywords
--   sand   data:  strings, directories, secondary hints, moved code
--   olive  ok:    additions, done, success
--   rose   special: escapes, regex, special punctuation, builtin tags (also ANSI magenta)
--   grays  variables = plain light gray, types = white, builtin types = gray
require("cinder")("cinder", {
	bg0 = "#080808",
	bg = "#0e0e0e",
	bg1 = "#1a1a1a",
	bg2 = "#262626",
	bg3 = "#3a3a3a",
	bg4 = "#5c5c5c",
	gray1 = "#8c8c8c",
	gray2 = "#a8a8a8",
	gray3 = "#c4c4c4",
	fg = "#e0e0e0",
	fg1 = "#ffffff",

	amber = "#ffb454",
	orange = "#ff8f40",
	rust = "#f0705a",
	brick = "#cc5a47", -- keywords: deeper than rust so errors stay distinct
	sand = "#e6c79a",
	rose = "#e0a0b0", -- Special
	olive = "#c2bd6e",

	amber_bg = "#4a3515",
	rust_bg = "#4a1f1a",
	olive_bg = "#33321a",
	sand_bg = "#3a2f20",
})
