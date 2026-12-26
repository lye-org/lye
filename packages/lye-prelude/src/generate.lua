--- Run by build.lua, in the output directory. A build script itself has neither ffi nor string.buffer.
local defs = require("lye-defs")
-- Load the facade first: the signature modules resolve lazy upward calls through the state table
-- the facade registers, and the prelude builder is one of those upward callers.
require("lye-signature")
local prelude = require("lye-signature.prelude")

local bytes = prelude.build(defs)
-- Lua source normalizes line endings in long strings, which would corrupt a 0x0d byte in the
-- snapshot. A decimal-escaped string literal preserves every byte exactly.
local escaped = {}
for index = 1, #bytes do escaped[index] = string.format("\\%03d", bytes:byte(index)) end
local file = assert(io.open(((...) or ".") .. "/prelude.lua", "wb"))
file:write("return \"", table.concat(escaped), "\"\n")
file:close()
