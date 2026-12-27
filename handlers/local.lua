---@type gpm.Handler
return {
	requires = {},

	options = {
		path = { "", path = true, help = "local file or folder to install" },
	},

	latest = function(ctx)
		local path = ctx.options.path ---@type string
		assert(path ~= "", "option path missing")
		return gpm.fs.sha256(path):sub(1, 12)
	end,

	install = function(ctx, _version)
		---@cast ctx.options.path string
		return gpm.fs.copy(ctx.options.path)
	end,
}
