--[[
	The prelude snapshot is generated from lye-defs' built definition text and embedded as one
	Lua long string. lye-prelude sits above both packages, so this step has no dependency cycle.
]]

local build = require("lde-build")

-- lde up to 0.11 has no build:lua, but gives the script all of Lua.
if build.lua then
	build:lua("generate.lua")
else
	assert(loadfile(build.outDir .. "/generate.lua"))(build.outDir)
end
-- Not a part of the package.
build:delete("generate.lua")
