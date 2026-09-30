-- Highlight definitions for cinder. Palette lives in colors/cinder.lua.
-- Usage: require("cinder")(name, palette)
return function(name, c)
	vim.cmd("hi clear")
	vim.o.background = "dark"
	vim.g.colors_name = name

	local groups = {
		-- Editor ------------------------------------------------------------
		Normal = { fg = c.fg, bg = c.bg },
		NormalNC = { link = "Normal" },
		NormalFloat = { fg = c.fg, bg = c.bg },
		FloatBorder = { fg = c.bg4, bg = c.bg },
		FloatTitle = { fg = c.amber, bg = c.bg, bold = true },
		FloatFooter = { link = "FloatTitle" },
		WinSeparator = { fg = c.bg3 },
		Cursor = { fg = c.bg, bg = c.amber },
		lCursor = { link = "Cursor" },
		CursorIM = { link = "Cursor" },
		TermCursor = { link = "Cursor" },
		CursorLine = { bg = c.bg1 },
		CursorColumn = { link = "CursorLine" },
		ColorColumn = { bg = c.bg1 },
		CursorLineNr = { fg = c.amber, bold = true },
		LineNr = { fg = c.bg4 },
		SignColumn = { fg = c.gray1 },
		FoldColumn = { fg = c.bg4 },
		Folded = { fg = c.gray2, bg = c.bg1 },
		EndOfBuffer = { fg = c.bg },
		NonText = { fg = c.bg4 },
		Whitespace = { fg = c.bg3 },
		SpecialKey = { fg = c.bg4 },
		Conceal = { fg = c.gray1 },
		Visual = { bg = c.bg3 },
		VisualNOS = { link = "Visual" },
		Search = { fg = c.amber, bg = c.amber_bg },
		IncSearch = { fg = c.bg, bg = c.amber, bold = true },
		CurSearch = { link = "IncSearch" },
		Substitute = { fg = c.bg, bg = c.rust },
		MatchParen = { fg = c.amber, bold = true, underline = true },
		QuickFixLine = { bg = c.bg2, bold = true },
		Directory = { fg = c.sand },
		Title = { fg = c.amber, bold = true },
		Question = { fg = c.amber },
		ModeMsg = { fg = c.fg1, bold = true },
		MoreMsg = { fg = c.amber },
		MsgArea = { fg = c.fg },
		MsgSeparator = { fg = c.bg4, bg = c.bg0 },
		ErrorMsg = { fg = c.rust, bold = true },
		WarningMsg = { fg = c.amber, bold = true },
		OkMsg = { fg = c.olive },
		StdoutMsg = { fg = c.fg },
		StderrMsg = { fg = c.rust },
		WildMenu = { link = "PmenuSel" },

		StatusLine = { fg = c.fg, bg = c.bg0 },
		StatusLineNC = { fg = c.gray1, bg = c.bg0 },
		StatusLineTerm = { link = "StatusLine" },
		StatusLineTermNC = { link = "StatusLineNC" },
		WinBar = { fg = c.fg, bg = c.bg },
		WinBarNC = { fg = c.gray1, bg = c.bg },
		TabLine = { fg = c.gray1, bg = c.bg0 },
		TabLineFill = { bg = c.bg0 },
		TabLineSel = { fg = c.fg1, bg = c.bg, bold = true },

		Pmenu = { fg = c.fg, bg = c.bg },
		PmenuSel = { bg = c.bg3, bold = true },
		PmenuKind = { fg = c.gray3, bg = c.bg },
		PmenuKindSel = { fg = c.gray3, bg = c.bg3 },
		PmenuExtra = { fg = c.gray1, bg = c.bg },
		PmenuExtraSel = { fg = c.gray1, bg = c.bg3 },
		PmenuMatch = { fg = c.amber, bg = c.bg, bold = true },
		PmenuMatchSel = { fg = c.amber, bg = c.bg3, bold = true },
		PmenuSbar = { bg = c.bg },
		PmenuThumb = { bg = c.bg4 },

		SpellBad = { undercurl = true, sp = c.rust },
		SpellCap = { undercurl = true, sp = c.amber },
		SpellLocal = { undercurl = true, sp = c.sand },
		SpellRare = { undercurl = true, sp = c.gray2 },

		-- Syntax -------------------------------------------------------------
		Comment = { fg = c.gray1 },
		Constant = { fg = c.orange },
		String = { fg = c.sand },
		Character = { link = "String" },
		Number = { fg = c.orange },
		Boolean = { fg = c.orange },
		Float = { link = "Number" },
		Identifier = { fg = c.fg },
		Function = { fg = c.amber }, -- functions: the only warm identifier
		Statement = { fg = c.brick }, -- keywords
		Operator = { fg = c.gray2 },
		Exception = { link = "Statement" },
		PreProc = { fg = c.gray3 },
		Type = { fg = c.fg1 },
		Special = { fg = c.rose },
		Delimiter = { fg = c.gray2 },
		Underlined = { underline = true },
		Ignore = { fg = c.bg4 },
		Error = { fg = c.rust },
		Todo = { fg = c.bg, bg = c.amber, bold = true },
		Debug = { fg = c.amber },
		Added = { fg = c.olive },
		Changed = { fg = c.amber },
		Removed = { fg = c.rust },

		-- Diff ---------------------------------------------------------------
		DiffAdd = { bg = c.olive_bg },
		DiffDelete = { fg = c.rust, bg = c.rust_bg },
		DiffChange = { bg = c.sand_bg },
		DiffText = { fg = c.amber, bg = c.amber_bg, bold = true },
		diffAdded = { link = "Added" },
		diffChanged = { link = "Changed" },
		diffRemoved = { link = "Removed" },
		diffFile = { fg = c.fg1, bold = true },
		diffLine = { fg = c.gray2 },

		-- Diagnostics / LSP ---------------------------------------------------
		DiagnosticError = { fg = c.rust },
		DiagnosticWarn = { fg = c.amber },
		DiagnosticInfo = { fg = c.fg1 },
		DiagnosticHint = { fg = c.gray2 },
		DiagnosticOk = { fg = c.olive },
		DiagnosticVirtualTextError = { fg = c.rust, bg = c.rust_bg },
		DiagnosticVirtualTextWarn = { fg = c.amber, bg = c.amber_bg },
		DiagnosticVirtualTextInfo = { fg = c.fg1, bg = c.bg1 },
		DiagnosticVirtualTextHint = { fg = c.gray2, bg = c.bg1 },
		DiagnosticVirtualTextOk = { fg = c.olive, bg = c.olive_bg },
		DiagnosticUnderlineError = { undercurl = true, sp = c.rust },
		DiagnosticUnderlineWarn = { undercurl = true, sp = c.amber },
		DiagnosticUnderlineInfo = { undercurl = true, sp = c.fg1 },
		DiagnosticUnderlineHint = { undercurl = true, sp = c.gray2 },
		DiagnosticUnderlineOk = { undercurl = true, sp = c.olive },
		DiagnosticUnnecessary = { fg = c.gray1 },
		DiagnosticDeprecated = { strikethrough = true, sp = c.gray2 },
		LspReferenceText = { bg = c.bg2 },
		LspReferenceRead = { link = "LspReferenceText" },
		LspReferenceWrite = { bg = c.bg2, underline = true },
		LspInlayHint = { fg = c.gray1 },
		LspCodeLens = { fg = c.gray1 },
		LspSignatureActiveParameter = { fg = c.amber, bold = true },
		SnippetTabstop = { bg = c.bg2 },

		-- Treesitter (only overrides; the rest fall back to legacy groups) ---
		["@variable"] = { fg = c.fg },
		["@variable.builtin"] = { link = "Statement" }, -- self/this read as keywords
		["@variable.parameter"] = { fg = c.fg },
		["@variable.member"] = { fg = c.fg },
		["@property"] = { link = "@variable.member" },
		["@constant"] = { fg = c.fg },
		["@constant.builtin"] = { fg = c.orange },
		["@module"] = { fg = c.gray3 },
		["@constructor"] = { link = "Function" },
		["@function.builtin"] = { link = "Function" },
		["@keyword.exception"] = { link = "Exception" },
		["@punctuation.bracket"] = { fg = c.gray2 },
		-- JSX/HTML: components & tag names amber (like functions), builtin tags white,
		-- attributes light gray, so attribute strings (sand) stand apart.
		["@tag"] = { fg = c.amber },
		["@tag.builtin"] = { link = "Special" },
		["@tag.attribute"] = { fg = c.gray3 },
		["@tag.delimiter"] = { fg = c.gray2 },
		["@string.escape"] = { link = "Special" },
		-- builtins stay quiet so Special stays rare
		["@type.builtin"] = { fg = c.gray3 },
		["@module.builtin"] = { fg = c.gray3 },
		-- Lua table braces are captured as @constructor; keep them as brackets
		["@constructor.lua"] = { link = "@punctuation.bracket" },
		["@string.special.url"] = { fg = c.sand, underline = true },
		["@markup.heading"] = { link = "Title" },
		-- heading ladder: warm -> gray (markdown, render-markdown, orgmode)
		["@markup.heading.1"] = { fg = c.amber, bold = true },
		["@markup.heading.2"] = { fg = c.sand, bold = true },
		["@markup.heading.3"] = { fg = c.fg1, bold = true },
		["@markup.heading.4"] = { fg = c.gray3, bold = true },
		["@markup.heading.5"] = { fg = c.gray2, bold = true },
		["@markup.heading.6"] = { fg = c.gray1, bold = true },
		["@markup.strong"] = { fg = c.fg1, bold = true },
		["@markup.italic"] = { italic = true },
		["@markup.strikethrough"] = { strikethrough = true },
		["@markup.link"] = { fg = c.amber },
		["@markup.link.url"] = { link = "@string.special.url" },
		["@markup.raw"] = { fg = c.sand },
		["@markup.list"] = { fg = c.amber },
		["@markup.quote"] = { fg = c.gray2 },
		["@comment.error"] = { fg = c.bg, bg = c.rust, bold = true },
		["@comment.warning"] = { fg = c.bg, bg = c.amber, bold = true },
		["@comment.note"] = { fg = c.bg, bg = c.gray3, bold = true },
		["@comment.todo"] = { link = "Todo" },
		["@diff.plus"] = { link = "Added" },
		["@diff.minus"] = { link = "Removed" },
		["@diff.delta"] = { link = "Changed" },

		-- Named colors used by lua/statusline.lua defaults --------------------
		Red = { fg = c.rust },
		Orange = { fg = c.orange },
		Yellow = { fg = c.amber },
		Green = { fg = c.olive },

		-- Local statusline / winbar (set here so they don't inherit odd links)
		StatuslineModeNormal = { fg = c.bg, bg = c.gray3, bold = true },
		StatuslineModeInsert = { fg = c.bg, bg = c.amber, bold = true },
		StatuslineModeVisual = { fg = c.bg, bg = c.sand, bold = true },
		StatuslineModeReplace = { fg = c.bg, bg = c.rust, bold = true },
		StatuslineModeCommand = { fg = c.bg, bg = c.fg1, bold = true },
		StatuslineModeOther = { fg = c.bg, bg = c.olive, bold = true },
		WinbarFilename = { link = "WinBarNC" },

		-- Plugins (mirrors the overrides from :GenColors) ---------------------
		CurrentWord = { link = "Visual" },
		BlinkCmpMenu = { link = "Pmenu" },
		BlinkCmpMenuBorder = { link = "FloatBorder" },
		BlinkCmpMenuSelection = { link = "PmenuSel" },
		BlinkCmpLabelMatch = { fg = c.amber, bold = true },
		BlinkCmpLabelDescription = { link = "Comment" },
		BlinkCmpSource = { link = "Comment" },
		BlinkCmpKind = { fg = c.gray2 },
		BlinkCmpGhostText = { fg = c.bg4 },
		BlinkCmpDocBorder = { link = "FloatBorder" },
		BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
		FzfLuaBorder = { link = "FloatBorder" },
		FzfLuaTitle = { link = "FloatTitle" },
		FzfLuaFzfMatch = { fg = c.amber },
		FzfLuaFzfPointer = { fg = c.amber },
		FzfLuaFzfPrompt = { fg = c.amber },
		-- Motion: orange = "jump here", amber = "what you typed".
		LeapLabel = { fg = c.bg, bg = c.orange, bold = true },
		LeapMatch = { fg = c.amber, bold = true, underline = true },
		QuickScopePrimary = { fg = c.orange, bold = true, underline = true },
		QuickScopeSecondary = { fg = c.sand, underline = true },

		-- Yank / put flash: background only, keeps syntax colors readable.
		YankyYanked = { bg = c.amber_bg },
		YankyPut = { bg = c.olive_bg },

		-- vim-matchup: words underlined, parens keep MatchParen.
		MatchWord = { underline = true, sp = c.amber },
		MatchParenCur = { bold = true },
		MatchWordCur = { underline = true, sp = c.amber },

		-- AI ghost text: dimmer than comments.
		NeoCodeiumSuggestion = { fg = c.bg4 },
		NeoCodeiumLabel = { fg = c.bg, bg = c.gray2, bold = true },
		NeoCodeiumSingleLineLabel = { fg = c.gray2, bold = true },

		-- Gutter / guides
		IblIndent = { fg = c.bg2 },
		IblScope = { fg = c.bg4 },
		GitSignsCurrentLineBlame = { fg = c.gray1 },

		-- render-markdown: tinted only on H1/H2, deeper levels stay flat.
		RenderMarkdownH1Bg = { bg = c.amber_bg },
		RenderMarkdownH2Bg = { bg = c.sand_bg },
		RenderMarkdownH3Bg = { bg = c.bg1 },
		RenderMarkdownH4Bg = { bg = c.bg1 },
		RenderMarkdownH5Bg = { bg = c.bg1 },
		RenderMarkdownH6Bg = { bg = c.bg1 },
		RenderMarkdownCode = { bg = c.bg1 },
		RenderMarkdownBullet = { fg = c.amber },

		-- orgmode
		["@org.headline.level1"] = { link = "@markup.heading.1" },
		["@org.headline.level2"] = { link = "@markup.heading.2" },
		["@org.headline.level3"] = { link = "@markup.heading.3" },
		["@org.headline.level4"] = { link = "@markup.heading.4" },
		["@org.headline.level5"] = { link = "@markup.heading.5" },
		["@org.headline.level6"] = { link = "@markup.heading.6" },
		["@org.keyword.todo"] = { fg = c.rust, bold = true },
		["@org.keyword.done"] = { fg = c.olive, bold = true },

		-- codediff: moved code was blue by default.
		CodeDiffMoveFrom = { fg = c.sand },
		CodeDiffMoveTo = { fg = c.sand },
		CodeDiffFiller = { fg = c.bg3 },

		CodeCompanionChatInfoBanner = { link = "Substitute" },
	}

	for name, spec in pairs(groups) do
		vim.api.nvim_set_hl(0, name, spec)
	end

	-- Terminal: grays + warm accents; blue/cyan/magenta stay muted grays.
	local term = {
		c.bg2, c.rust, c.olive, c.amber, c.gray2, c.rose, c.gray3, c.fg,
		c.bg4, c.rust, c.olive, c.amber, c.gray3, c.rose, c.fg, c.fg1,
	}
	for i, color in ipairs(term) do
		vim.g["terminal_color_" .. (i - 1)] = color
	end
end
