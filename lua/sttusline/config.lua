local type = type
local require = require

local mode = require("sttusline.components.mode")
local git_branch = require("sttusline.components.git-branch")
local git_diff = require("sttusline.components.git-diff")
local filename = require("sttusline.components.filename")
local diagnostics = require("sttusline.components.diagnostics")
local lsps_formatters = require("sttusline.components.lsps-formatters")
local copilot_loading = require("sttusline.components.copilot-loading")
local indent = require("sttusline.components.indent")
local encoding = require("sttusline.components.encoding")
local pos_cursor = require("sttusline.components.pos-cursor")
local pos_cursor_progress = require("sttusline.components.pos-cursor-progress")

local M = {}

local configs = {
	-- statusline_color = "#1e2030",
	-- statusline_color = "StatusLine",
	-- on_attach = function(create_update_group) end
	disabled = {
		filetypes = {},
		buftypes = {
			"terminal",
		},
	},
	components = {
		mode,
		filename,
		git_branch,
		git_diff,
		"%=",
		diagnostics,
		lsps_formatters,
		copilot_loading,
		indent,
		encoding,
		pos_cursor,
		pos_cursor_progress,
	},
}

M.setup = function(user_opts)
	M.apply_user_config(user_opts)

	if type(configs.on_attach) == "function" then
		local create_update_group = require("sttusline.api").create_update_group
		configs.on_attach(create_update_group)
	end

	if configs.statusline_color then
		require("sttusline.highlight").set_hl("StatusLine", { bg = user_opts.statusline_color })
	end

	return configs
end

M.apply_user_config = function(opts, target)
	target = target or configs
	if type(opts) == "table" then
		for k, v in pairs(opts) do
			if type(v) == type(target[k]) then
				-- if is table and not array
				if type(v) == "table" and v[1] == nil and next(v) then
					M.apply_user_config(v, target[k])
				else
					target[k] = v
				end
			elseif not target[k] then
				target[k] = v
			end
		end
	end
	return target
end

M.get_config = function() return configs end

return M
