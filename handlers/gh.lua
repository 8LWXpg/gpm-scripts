---@class Asset
---@field browser_download_url string
---@field name string

---@class Release
---@field name string
---@field assets Asset[]

local url = ""

---@type gpm.Handler
return {
	requires = { "7z" },

	options = {
		repo = { "", help = "GitHub repository" },
		pattern = { "", help = "asset filtering pattern" },
	},

	latest = function(ctx)
		---@cast ctx.options.repo string
		---@cast ctx.options.pattern string
		assert(ctx.options.repo:match("^[%w_-]+/[%w_.-]+$") ~= nil, "option --repo is not owner/repo pattern")
		assert(ctx.options.pattern ~= "", "option --pattern missing")

		---@type Release
		local response = gpm.http.get_json("https://api.github.com/repos/" .. ctx.options.repo .. "/releases/latest")
		for _, a in ipairs(response.assets) do
			if a.name:find(ctx.options.pattern, 1, true) ~= nil then
				url = a.browser_download_url
				break
			end
		end
		assert(url == "", "no matching pattern '" .. ctx.options.pattern .. "' in release assets")
		return response.name
	end,

	install = function(ctx, _version)
		local dl = gpm.http.download(url)
		if dl:match("%.zip$") ~= nil or dl:match("%.7z$") ~= nil or dl:match("%.rar$") ~= nil then
			gpm.sh["7z"]("e", dl, "-o.", "-r", ctx.name, "-y", "-bso0", "-bsp0")
			return ctx.name
		elseif dl:match("%.tar%.%a+$") ~= nil then
			gpm.sh.tar("-xf", dl, "*/" .. ctx.name)
			return gpm.fs.find("**/" .. dl)
		else
			return dl
		end
	end,
}
