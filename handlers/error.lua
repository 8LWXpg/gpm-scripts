---@type gpm.Handler
return {
	requires = {},

	options = {},

	latest = function(_ctx)
		return gpm.sh.error()
	end,

	install = function(_ctx, _version)
		return gpm.sh.error()
	end,
}
