local get_rex_binary = function()
	local platform, platform_err = rex.exec({ "uname", "-s" }, { timeout = 5 })
	if platform == nil or not platform.ok then
		-- stylua: ignore
		error("Could not detect operating system: " .. tostring(platform_err or (platform and platform.stderr) or "uname failed"), 0)
	end

	local platform_name = platform.stdout:gsub("[\r\n]+$", "")

	if platform_name == "Darwin" then
		return os.getenv("HOME")
			.. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
	end

	local rex_bin

	if platform_name == "Linux" then
		-- stylua: ignore
		local located, locate_err = rex.exec({ "/bin/sh", "-c", "command -v rex" }, { timeout = 5 })
		if located == nil or not located.ok then
			-- stylua: ignore
			error("Could not find rex in PATH: " .. tostring(locate_err or (located and located.stderr) or "command -v failed"), 0)
		end

		rex_bin = located.stdout:gsub("[\r\n]+$", "")
	end

	if rex_bin == "" then
		error("Could not find rex in PATH", 0)
	end

	return rex_bin
end

return {
	PROJECTS_ROOT = os.getenv("REX_PROJECTS_ROOT") or (os.getenv("HOME") .. "/Projects"),
	REX_BIN = get_rex_binary(),
	PWD = os.getenv("PWD"),
}
