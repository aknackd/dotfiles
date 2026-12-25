local consts = require("consts")
local utils = require("utils")

rex.action({
	name = "open_project",
	title = "Open Project…",
	description = "Choose a project directory and name its Rex session.",
	category = "Projects",
	run = function(ctx, args)
		local root = consts.PROJECTS_ROOT

		if root:sub(1, 1) ~= "/" then
			local cwd = consts.PWD
			if cwd == nil or cwd:sub(1, 1) ~= "/" then
				local pwd, pwd_err = rex.exec({ "pwd" }, { timeout = 5 })
				if pwd == nil or not pwd.ok then
					error(
						"could not resolve REX_PROJECTS_ROOT: "
							.. tostring(pwd_err or (pwd and pwd.stderr) or "pwd failed"),
						0
					)
				end
				cwd = pwd.stdout:gsub("[\r\n]+$", "")
			end
			root = cwd .. "/" .. root
		end

		root = root:gsub("/+$", "")
		if root == "" then
			root = "/"
		end

		-- stylua: ignore
		local found, find_err = rex.exec({
			"find", root, "-mindepth", "1", "-maxdepth", "1", "-type", "d", "-print0",
		}, { timeout = 10 })
		if found == nil then
			error("Could not list project directories: " .. tostring(find_err), 0)
		end
		if not found.ok then
			error("Could not list project directories: " .. found.stderr, 0)
		end

		local items = {}
		local names_by_path = {}
		for path in found.stdout:gmatch("([^%z]+)%z") do
			local name = path:match("([^/]+)$")
			if name ~= nil then
				items[#items + 1] = {
					id = path,
					title = name,
					subtitle = path,
					icon = "folder",
				}
				names_by_path[path] = name
			end
		end

		if #items == 0 then
			error("No directories found under " .. consts.PROJECTS_ROOT)
		end
		if #items > 2000 then
			error("too many project directories for the Rex picker (maximum 2,000)", 0)
		end

		table.sort(items, function(a, b)
			return a.title < b.title
		end)

		local choice = rex.ui.pick({
			title = "Choose a project",
			placeholder = "Filter directories...",
			items = items,
		})
		if not choice then
			return
		end

		local project_name = names_by_path[choice]
		local session_name, why = rex.ui.input({
			title = "Session name",
			placeholder = "Enter a session name...",
			value = project_name,
			confirm = "Continue",
		})
		if session_name == nil or why ~= nil then
			return
		end

		-- @@@ This doens't quite work yet
		-- local session_id = utils.get_session_id(session_name)
		-- if session_id ~= nil then
		-- 	rex.client.queue("session.select", { session_id = session_id })
		-- 	return
		-- end

		local info = utils.create_session(session_name, choice)

		local window = info.initial_windows and info.initial_windows[1]
		if not info.session_id or not window or not window.window_id then
			error("rex new output did not include the expected session/window IDs")
		end

		-- Requires remote control to be enabled
		rex.client.queue("session.select", {
			session_id = info.session_id,
			window_id = window.window_id,
		})
	end,
})
