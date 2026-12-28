# Getting started

lye finds mistakes in Lua code before you run it: values which may be `nil`, misspelled fields, wrong arguments. It is a program for the command line, a formatter, and a language server for your editor.

It is made for LuaJIT, and turns `ffi.cdef` into types. In an [lde](https://lde.sh) package it also knows where all modules are.

> [!NOTE]
> lye reads Lua. For Teal, see [its own type checker](https://lde.sh/docs/runtime/getting-started/teal).

## Check your code

Put [the binary for your platform](https://github.com/lye-org/lye/releases/latest) on your `PATH` as `lye`. With lde, `lde install lye` does that. Then:

```sh
lye check
```

There is nothing to set up. Take this file, `src/init.lua`:

```lua
---@class User
---@field name string
---@field email string?

---@param user User
---@return string?
local function getDomain(user)
	return user.email:match("@(.+)") -- error: `user.email` is possibly nil
end

print(getDomain({ name = "Ada" }))
```

```text
src/init.lua:8:9: error: `user.email` is possibly nil
lye: 1 file checked, 1 error
```

The `?` says that a user may have no email, so the code has to look first:

```lua
---@class User
---@field name string
---@field email string?

---@param user User
---@return string?
local function getDomain(user)
	if not user.email then return nil end
	return user.email:match("@(.+)")
end

print(getDomain({ name = "Ada" }))
```

`lye check` ends with exit code 1 if there are errors, so it works in CI as it is. A second run only looks at what has changed.

| | |
| --- | --- |
| `lye check src tests` | Only these files and directories |
| `lye check --pretty` | With the line of code, and a mark below it |
| `lye check --codes` | With the [code](configuration.md#codes) of each finding |

> [!TIP]
> With lde, `lde x lye check` works without installing it.

## Format your code

```sh
lye format          # changes the files
lye format --check  # only names them, with exit code 1 if there are any
```

It takes the indentation from your `.editorconfig`, if there is one.

## In your editor

**VS Code:** install [lye](https://marketplace.visualstudio.com/items?itemName=lde-org.lye). It brings all it needs.

Other editors start `lye`, so it has to be on your `PATH`.

**Neovim** (0.11 or newer):

```lua
vim.lsp.config("lye", {
	cmd = { "lye", "--stdio" },
	root_markers = { "lde.json", "lye.json", ".git" },
	filetypes = { "lua" },
})
vim.lsp.enable("lye")
```

**Zed:** install [`editors/zed`](../editors/zed) as a dev extension.

**Anything else** which speaks the Language Server Protocol: the command is `lye --stdio`.

> [!WARNING]
> Turn off other language servers for Lua, or you see everything twice.

## Do I have to annotate everything?

No. Most types come from the code: what you assign, what a function returns, what an `if` has ruled out. Start with these:

1. Parameters of functions. Nothing else says what they are.
2. Tables which you hand around, as a [class](annotations.md#classes). lye can then find misspelled fields in them.
3. Data from outside, like a decoded JSON file.
