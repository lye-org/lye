# Configuration

Settings are in `lye.json`, in the root of your project. `lye init` makes one. All are optional, and an empty file is fine:

```json
{
	"$schema": "https://raw.githubusercontent.com/lye-org/lye/master/schemas/lye.schema.json",
	"strict": true,
	"exclude": ["vendor/**"],
	"diagnostics": {
		"severity": { "unused-local": "error" },
		"disable": ["deprecated"]
	}
}
```

With `$schema`, your editor completes the names.

## Settings

| | |
| --- | --- |
| `strict` | Also reports `any` and tables of which nothing is known. Good for new projects |
| `exclude` | Files which `lye check` leaves out. Others can still `require` them |
| `diagnostics.severity` | `error`, `warning`, `hint` or `off` for a [code](#codes) |
| `diagnostics.disable` | A list of codes to turn off |
| `requirePaths` | Where modules are, like in `package.path`: `["lib/?.lua"]`. Not needed in an lde package |
| `target` | The platform to check for: `{ "os": "Windows", "arch": "x64" }`. By default your own |
| `features` | [Feature flags](https://lde.sh/docs/package-manager/features/optional-dependencies) of your package which are on, or `"all"` |
| `autoSync` | `false` if lye must not run `lde sync` when dependencies are missing |
| `plugins` | For [other languages which become Lua](../packages/lye-plugin). `"!ffi"` turns off one that is built in |

## For one place

```lua
---@diagnostic disable-next-line: unused-local
local reserved = 1

---@diagnostic disable: undefined-global
print(fromTheHost)
---@diagnostic enable: undefined-global
```

Without a code, all of them are off there.

A name which starts with `_` is never reported as unused.

## Globals of a host

Games and editors bring globals of their own, and lye reports them as `undefined-global`. Describe them in a file of your project, like `types/host.lua`:

```lua
---@meta

---@class Host
---@field version string
host = {}

---@param name string
function host.spawn(name) end
```

## Codes

`lye check --codes` shows them.

| Code | Reported when | |
| --- | --- | --- |
| `type` | A value has another type than the one which is asked for | error |
| `nil-read` | A value is used which may be `nil` | error |
| `missing-field` | A class has no such field | error |
| `unknown` | A value is used of which nothing is known | error |
| `call`, `index`, `operator` | It cannot be called, indexed or calculated with | error |
| `missing-return` | Not every way through a function returns what it says | error |
| `missing-module` | `require` finds nothing | error |
| `unknown-type`, `duplicate-type` | An annotation names a type which is not there, or there twice | error |
| `visibility`, `const`, `const-field` | Something private is used, or something constant changed | error |
| `dead-code` | Code can never run | error |
| `syntax`, `cdef` | It is no Lua, or no C | error |
| `undefined-global` | Nothing sets this global | warning |
| `unused-local` | A local is never used | warning |
| `missing-argument`, `too-many-arguments` | A call has too few or too many | warning |
| `index-out-of-bounds` | A list or array is shorter than that | warning |
| `discard` | The result of a `---@nodiscard` function is not used | warning |
| `deprecated` | Something with `---@deprecated` is used | hint |
| `no-any`, `plain-table`, `unsafe-any`, `opaque-cdata` | `any`, `table` or `ffi.cdata*` is used | only with `strict` |

## In CI

With lde, in `.github/workflows/check.yml`:

```yaml
on: push
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: lde-org/setup-lde@master
      - run: lde x lye check
      - run: lde x lye format --check
```
