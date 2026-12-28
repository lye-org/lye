# Annotations

Annotations are comments which start with `---@`. They change nothing when your program runs. If you know them from lua-language-server, they are the same here.

## Functions

```lua
---@param name string
---@param times integer?
---@return string
local function greet(name, times)
	return ("Hello " .. name .. "! "):rep(times or 1)
end

greet("Ada")
greet("Ada", 2)
greet(12) -- error: argument to `greet`: expected `string`, found `12`
```

Several results get one line each, and may have names. `...` is for any number of arguments:

```lua
---@param file string
---@param ... string
---@return string? text
---@return string? err # Only if there is no text.
local function read(file, ...)
	local handle, err = io.open(file)
	if not handle then return nil, err end
	print(...)
	return handle:read("*a")
end

print(read("notes.txt", "a", "b"))
```

## Types

| | |
| --- | --- |
| `string`, `number`, `integer`, `boolean`, `nil` | |
| `string?` | A string or `nil` |
| `string \| number` | One of them |
| `"read" \| "write"` | One of these values |
| `string[]` | A list |
| `table<string, number>` | A table with these keys and values |
| `{ name: string, age: integer? }` | A table with these fields |
| `{ string, number }` | A list with exactly these two |
| `fun(name: string): boolean` | A function |
| `unknown` | Anything. Find out what it is before you use it |
| `any` | Anything, and lye checks nothing about it |

Give one to a variable with `---@type`:

```lua
---@type table<string, number>
local scores = {}

---@type "easy" | "hard"
local level = "easy"

scores.Ada = 10
scores.Bob = "ten" -- error: expected `number`, found `"ten"`
level = "medium" -- error: expected `"easy"|"hard"`, found `"medium"`
print(scores, level)
```

`---@alias` names a type:

```lua
---@alias Mode "read" | "write"

---@param mode Mode
local function open(mode) print(mode) end

open("append") -- error: argument to `open`: expected `Mode`, found `"append"`
```

`---@enum` makes a type of the values in a table:

```lua
---@enum Color
local Color = { red = 1, green = 2 }

---@param color Color
local function paint(color) print(color) end

paint(Color.red)
paint(7) -- error: argument to `paint`: expected `Color`, found `7`
print(Color.blue) -- error: no field `blue` on `{ green: 2, red: 1 }`
```

## Classes

```lua
---@class Point
---@field x number
---@field y number
---@field private cached number?
local Point = {}
Point.__index = Point

---@param x number
---@param y number
---@return Point
function Point.new(x, y)
	return setmetatable({ x = x, y = y }, Point)
end

---@param other Point
---@return number
function Point:distance(other)
	return math.sqrt((self.x - other.x) ^ 2 + (self.y - other.y) ^ 2)
end

local origin = Point.new(0, 0)
print(origin:distance({ x = 3, y = 4 }))
print(origin.z) -- error: no field `z` on `Point`
print(origin.cached) -- error: field `cached` is private to `Point`
```

Every table with the right fields is a `Point`, as with `{ x = 3, y = 4 }` here.

`---@class Child: Parent` has the fields of another class as well. `---@field const id number` can only be set when the object is made.

> [!NOTE]
> A table without a class is open: lye does not complain if you read a field from it which it has not seen, as other code may have added it. Misspelled fields are only found in classes.

## What an `if` knows

lye follows your code. After a check, the type is what is left:

```lua
---@param value string | number | nil
---@return string
local function show(value)
	if value == nil then return "nothing" end
	if type(value) == "string" then return value:upper() end
	return ("%.2f"):format(value)
end

local home = os.getenv("HOME")
print(#home) -- error: `home` is possibly nil
print(#(home or ""), show(1))

local file = assert(io.open("notes.txt")) -- Not nil from here on.
file:close()
```

It also tells apart classes which have a field with different values:

```lua
---@class Circle
---@field kind "circle"
---@field radius number

---@class Square
---@field kind "square"
---@field side number

---@param shape Circle | Square
---@return number
local function getArea(shape)
	if shape.kind == "circle" then return math.pi * shape.radius ^ 2 end
	return shape.side ^ 2
end

print(getArea({ kind = "circle", radius = 2 }))
```

## When you know more than lye

```lua
---@param text string
---@return unknown
local function decode(text) return text end

---@class Settings
---@field theme string

local settings = decode("...") --[[@as Settings]]
print(settings.theme)
```

`--[[@as Settings]]` is believed and not checked, so use it where data comes in, and not to make an error go away.

## Generics

For functions which work with any type, and keep it:

```lua
---@generic T
---@param list T[]
---@param keep fun(item: T): boolean
---@return T[]
local function filter(list, keep)
	local found = {}
	for _, item in ipairs(list) do
		if keep(item) then found[#found + 1] = item end
	end
	return found
end

local long = filter({ "ada", "grace" }, function(name) return #name > 3 end)
print(long)
```

`long` is a `string[]`, and `name` is a string, without saying so. A class can have them, too:

```lua
---@class Box<T>
---@field value T

---@type Box<number>
local box = { value = 1 }
box.value = "one" -- error: expected `number`, found `"one"`
```

## More

| | |
| --- | --- |
| `---@overload fun(id: integer): User` | Another way to call the function below |
| `---@nodiscard` | Whoever calls it has to use the result |
| `---@deprecated` | Marks each use |
| `---@interface Reader` | Like a class, for others to implement |
| `---@return Self` | The class on which the method was called, also if that is a child |
| `---@opaque UserId integer` | An integer, but no other integer is taken for it |
| `Partial<T>`, `Required<T>`, `Pick<T, K>`, `Omit<T, K>`, `keyof T` | Types made from others, as in TypeScript |

[The guide of lye](guide.md) has all of them in detail.
