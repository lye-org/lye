# FFI

lye reads your `ffi.cdef`, so C types need no annotations of their own:

```lua
local ffi = require("ffi")

ffi.cdef [[
	typedef struct { int width, height; uint8_t *pixels; } Image;
]]

local Image = ffi.typeof("Image")
local Bytes = ffi.typeof("uint8_t[?]")

local image = Image(4, 4)
local memory = Bytes(image.width * image.height)
image.pixels = memory
image.pixels[0] = 255
image.size = 1 -- error: no field `size` on `Image`
image.width = "wide" -- error: expected `number`, found `"wide"`
```

> [!TIP]
> Do you have a `---@class Image` with the same fields, from another language server? Delete it.

## Names of C types

Use the name of a struct in annotations as it is. For the others:

| C | In an annotation |
| --- | --- |
| `Image` | `Image` |
| `Image *` | `ffi.ptr<Image>` |
| `uint8_t *` | `ffi.ptr<ffi.uint8_t>` |
| `int[4]` | `ffi.array<ffi.int, 4>` |
| `int[?]` | `ffi.array<ffi.int>` |
| `size_t`, `int64_t`, `double` | `ffi.size_t`, `ffi.int64_t`, `ffi.double` |
| `void *` | `ffi.ptr<unknown>` |
| Anything of C | `ffi.cdata*` |

```lua
local ffi = require("ffi")

---@param bytes ffi.ptr<ffi.uint8_t>
---@param size integer
---@return integer
local function sum(bytes, size)
	local total = 0
	for index = 0, size - 1 do total = total + bytes[index] end
	return total
end

print(sum(ffi.new("uint8_t[16]"), 16))
```

An array can be used where a pointer is asked for, as in C.

An index outside of an array is found if its size and the index are known. Behind a pointer, nobody knows how much there is:

```lua
local ffi = require("ffi")
local four = ffi.new("int[4]")
four[4] = 1 -- warning: index 4 is out of bounds for `ffi.array<ffi.int, 4>`
```

## Callbacks

A function gets its parameters from the C type:

```lua
local ffi = require("ffi")
ffi.cdef [[ typedef int (*compare)(const int *a, const int *b); ]]

local compare = ffi.cast("compare", function(a, b)
	return a[0] - b[0] -- Both are pointers to an int.
end)
print(compare)
```

## Code for one platform

`jit.os`, `jit.arch` and `ffi.os` are known before your program runs. lye checks the branch for your machine, and leaves out the others:

```lua
if jit.os == "Windows" then
	print("Windows")
else
	print("all others")
end
```

To check the Windows part on Linux, set [`target`](configuration.md#settings).

## What it does not see

- C types which another file declares. Put a type into the file which uses it, or a forward declaration like `typedef struct Image Image;`.
- Whether a pointer is still valid, and whether something is freed twice.
