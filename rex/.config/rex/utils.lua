local consts = require("consts")

local M = {}

local actions_loaded = false

-- Automatically load all actions defined in ./actions
M.load_actions = function()
	if actions_loaded then
		return
	end

	local source = debug.getinfo(1, "S").source
	local config_dir = source:match("^(.*/)")
	if config_dir == nil then
		error("Could not locate the Rex config directory", 0)
	end

	-- stylua: ignore
	local found, find_err = rex.exec({
		"find", config_dir .. "actions", "-maxdepth", "1", "-type", "f", "-name", "*.lua", "-print0",
	}, { timeout = 5 })
	if found == nil then
		error("Could not find action scripts: " .. tostring(find_err), 0)
	end
	if not found.ok then
		error("Could not find action scripts: " .. found.stderr, 0)
	end

	local modules = {}
	for path in found.stdout:gmatch("([^%z]+)%z") do
		local name = path:match("([^/]+)%.lua$")
		if name ~= nil then
			modules[#modules + 1] = "actions." .. name
		end
	end

	table.sort(modules)

	for _, module in ipairs(modules) do
		require(module)
	end

	actions_loaded = true
end

-- Creates a new session
M.create_session = function(name, dir)
	-- stylua: ignore
	local created, create_err = rex.exec({
		consts.REX_BIN, 'new', name, '--cwd', dir, '--json'
	})
	if not created then
		error("Could not run rex new: " .. tostring(create_err))
	end
	if not created.ok then
		error("rex new failed: " .. (created.stderr or "unknown error"))
	end

	local info, json_error = rex.json.decode(created.stdout)
	if not info then
		error("Could not parse rex new output: " .. tostring(json_error))
	end

	return info
end

M.get_session_id = function(name)
	-- stylua: ignore
	local sessions, err = rex.exec({ consts.REX_BIN, 'session', 'list', '--json' })
	if not sessions then
		error("Could not run rex session list: " .. tostring(err))
	end
	if not sessions.ok then
		error("rex session list failed: " .. tostring(err))
	end

	local data, err = rex.json.decode(sessions.stdout)
	if not data then
		error("Could not parse rex session list output: " .. tostring(err))
	end

	local session_id = nil
	for _, session in ipairs(data.sessions or {}) do
		if session.label == name then
			session_id = session.session_id
			break
		end
	end

	return session_id
end

return M
