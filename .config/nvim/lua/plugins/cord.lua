-- The server binary is downloaded separately, so it only tracks the repo if updated alongside it.
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("user_cord", { clear = true }),
	callback = function(ev)
		if ev.data.spec.name ~= "cord" or ev.data.kind ~= "update" then
			return
		end
		if not ev.data.active then
			vim.cmd.packadd("cord")
		end
		vim.cmd("Cord update")
	end,
})

vim.pack.add({
	{ src = "https://github.com/vyfor/cord.nvim", name = "cord" },
})

-- Read the filetype directly: cord's opts also carry file and workspace names.
local function with_filetype(verb)
	return function()
		local filetype = vim.bo.filetype
		return verb .. " " .. (filetype ~= "" and filetype or "a file")
	end
end

-- Every text is overridden on purpose: the defaults can include names.
require("cord").setup({
	text = {
		default = "Using Neovim",
		workspace = "",
		editing = with_filetype("Editing"),
		viewing = with_filetype("Viewing"),
		file_browser = "Browsing files",
		plugin_manager = "Managing plugins",
		lsp = "Configuring LSP",
		docs = "Reading docs",
		vcs = "Using git",
		notes = "Taking notes",
		debug = "Debugging",
		test = "Testing",
		diagnostics = "Fixing problems",
		games = "Playing a game",
		terminal = "Using the terminal",
		dashboard = "Home",
	},
	hooks = {
		-- Icon tooltips may stay, unless one is the file or workspace name.
		post_activity = function(opts, activity)
			for key, value in pairs(activity and activity.assets or {}) do
				if value == opts.filename or value == opts.workspace then
					activity.assets[key] = nil
				end
			end
		end,
	},
})

-- Only show up while Neovim is in use, so games etc. get the status to themselves.
local hide_delay_ms = 60 * 1000
local hide_timer = assert(vim.uv.new_timer())
local hidden = false
local focus_group = vim.api.nvim_create_augroup("user_cord_focus", { clear = true })

vim.api.nvim_create_autocmd("FocusLost", {
	group = focus_group,
	callback = function()
		hide_timer:start(
			hide_delay_ms,
			0,
			vim.schedule_wrap(function()
				-- FocusGained may have stopped the timer after this was already queued.
				if vim.g.cord_focused then
					return
				end
				hidden = true
				vim.cmd("Cord presence hide")
			end)
		)
		vim.g.cord_focused = false
	end,
})

vim.api.nvim_create_autocmd("FocusGained", {
	group = focus_group,
	callback = function()
		vim.g.cord_focused = true
		hide_timer:stop()
		if hidden then
			hidden = false
			vim.cmd("Cord presence show")
		end
	end,
})
