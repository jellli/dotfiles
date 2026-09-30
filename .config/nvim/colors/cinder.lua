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
--   grays  warm ash ramp gray1..gray7 -> fg -> fg1; syntax layers by value:
--          comment < delimiter < bracket < operator/module < member < param < var < type
require("cinder")("cinder", {
	bg0 = "#090807",
	bg = "#0f0e0c",
	bg1 = "#1b1a18",
	bg2 = "#272624",
	bg3 = "#3c3a37",
	bg4 = "#5e5c58",
	-- warm ash ramp: each step R+2 / B-5 off neutral, ~14 apart in value
	gray1 = "#706e69", -- inlay hints, unused code
	gray2 = "#8e8c87", -- comments
	gray3 = "#9c9a95", -- , ; delimiters
	gray4 = "#aaa8a3", -- brackets, tag < >
	gray5 = "#b8b6b1", -- operators, modules
	gray6 = "#c6c4bf", -- members, builtin types, tag attributes
	gray7 = "#d4d2cd", -- parameters
	fg = "#e2e0db", -- variables, text
	fg1 = "#f0eee9", -- types (one ramp step above fg, not pure white)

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
