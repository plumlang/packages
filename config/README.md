# config

Layered configuration for Plumlang programs: start from defaults, lay a
TOML or JSON file over them, then environment variables with a prefix,
and read the result with typed getters whose errors say which key is
missing or wrong, and where its value came from.

## Install

```sh
plum add config
```

## Example

```plum
seed config

plant c = config.Config()
c.defaults({
    "server": {"host": "127.0.0.1", "port": 8080},
    "debug": bad,
    "allowed_origins": ["http://localhost"],
})
c.load_file("app.toml", optional: good)   # a missing file is fine
c.load_env("MYAPP")                        # MYAPP_SERVER_PORT=9000, MYAPP_DEBUG=yes, ...

drop(c.get_str("server.host"), c.get_int("server.port"), c.get_bool("debug"))
drop(c.get_strs("allowed_origins"))
drop(c.int_or("workers", 4))               # 4 when nobody set it
drop(c.source("server.port"))              # defaults, app.toml or env:MYAPP_SERVER_PORT

try {
    c.require(["server.port", "database.url"])
} catch e: config.ConfigError {
    drop(e.message)                        # config: missing required settings: database.url
}
drop(c.describe())                         # every key, value and source (secrets hidden)
```

With `app.toml`:

```toml
debug = true

[server]
port = 9000
```

## How layers work

Keys are dotted paths into nested tables: `server.port` is `port` in the
`[server]` table (or the `"server"` object in JSON). Each layer replaces
the keys it has and keeps the rest; later layers win. The usual order is
`defaults`, then `load_file`, then `load_env`, then `set` for command-line
options.

`load_env(prefix)` looks, for every key already known, for an environment
variable named after it: the prefix, then the key in capitals with `.`
and `-` turned into `_` (`server.port` with `MYAPP` is
`MYAPP_SERVER_PORT`). The text is read as the type the key has now: a
whole number for an int, `true/false/yes/no/on/off/1/0` for a bool, a
JSON array or comma-separated items for a list, and text otherwise. A
value that doesn't fit is a `ConfigError` naming the variable. Keys with
no default can be named in `extra`.

## API

### Config

| Method | What it does |
|---|---|
| `defaults(values: Json)` | lay nested plain data over the configuration (source "defaults") |
| `merge(values: Json, source: str)` | the same with a source name of your own |
| `load_file(file: str, optional: bool = bad) -> bool` | a `.toml` or `.json` file; `IOError` if missing unless `optional` |
| `load_toml(text, source = "toml")`, `load_json(text, source = "json")` | from text |
| `load_env(prefix: str, extra: list[str] = []) -> list[str]` | environment variables; gives the keys they set |
| `set(key: str, value: Json)` | one key (source "set") |
| `get_str`, `get_int`, `get_float`, `get_bool` `(key) -> T` | typed values; `ConfigError` if missing or the wrong type |
| `get_strs(key) -> list[str]`, `get_ints(key) -> list[int]` | lists (or comma-separated text) |
| `str_or`, `int_or`, `float_or`, `bool_or` `(key, default) -> T` | the default when missing (a wrong type is still an error) |
| `get(key) -> Json` | the raw value; a table as a map; null when missing |
| `has(key) -> bool`, `keys() -> list[str]`, `source(key) -> str?` | what is set, and by which layer |
| `require(keys: list[str])` | one `ConfigError` naming every missing key |
| `section(prefix) -> Config` | the keys under a table, without the prefix |
| `to_json() -> Json` | everything as nested plain data (for `json.stringify` or `toml.stringify`) |
| `describe(hide = ["password", "secret", "token", "key"]) -> str` | each key, value and source on a line; matching keys shown as `***` |
| `env: (str) -> str?` | where environment variables come from (`os.env`; replace it in tests) |

The getters are forgiving about text, which is what environment variables
and some files give: `get_int` takes `9000` or `"9000"`, `get_bool` takes
`true` or `"yes"`, `get_str` writes numbers and bools as text.

### Functions and errors

| Name | What it does |
|---|---|
| `from_defaults(values: Json) -> Config` | a configuration from defaults |
| `env_name(prefix: str, key: str) -> str` | the variable `load_env` reads for `key` |
| `parse_bool(text: str) -> bool?` | true/false, yes/no, on/off, 1/0 in any case |
| `ConfigError` | an `Error` with `key`, for missing keys and wrong types |

## Limitations

- `load_env` can only look for names it knows (keys already set, and
  `extra`): Plumlang 2.3 can't list the environment.
- Keys can't contain `.`, since it separates tables. TOML dates and
  times come through as text, as the `toml` module gives them.
- An empty table in a file adds nothing; a value replaces a table of the
  same name, and a table a value.
- No YAML, INI or `.env` files, and no watching files for changes.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
