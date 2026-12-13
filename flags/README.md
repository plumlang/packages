# flags

Declarative command-line parsing for Plumlang programs: say what the
program takes, and `flags` parses `os.args()`, writes `--help` and
`--version`, and explains mistakes with a suggestion.

## Install

```sh
plum add flags
```

## Example

```plum
seed os
seed flags

plant cli = flags.new("greet", "Say hello", version: "1.0.0")
cli.flag("loud", "Shout it", short: "l")
cli.option("name", "Who to greet", short: "n", default: "world")
cli.int_option("times", "How many times", short: "t", default: 1)
cli.many("tag", "Add a tag (repeatable)")
cli.rest("files", "Files to greet too")

plant args = cli.parse_or_exit(os.args())
plant text = "Hello, {args.str("name")}!"
for i in 0..args.int("times") {
    drop(if args.bool("loud") { text.upper() } else { text })
}
drop(args.list("tag"), args.list("files"))
```

```text
$ plum run greet.plum -lt2 --name=Ada
HELLO, ADA!
HELLO, ADA!
[] []

$ plum run greet.plum --nmae Ada
error: unknown option '--nmae'
  hint: did you mean '--name'?

Usage: greet [options] [files...]

For more information, try '--help'.

$ plum run greet.plum --help
Say hello

Usage: greet [options] [files...]

Arguments:
  [files...]   Files to greet too

Options:
  -l, --loud           Shout it
  -n, --name <NAME>    Who to greet [default: world]
  -t, --times <N>      How many times [default: 1]
      --tag <TAG>...   Add a tag (repeatable)
  -h, --help           Show this help
  -V, --version        Show the version
```

Subcommands, git style:

```plum
plant cli = flags.new("notes", "Keep notes")
cli.flag("verbose", short: "v")                      # works before or after the subcommand
plant add = cli.command("add", "Add a note")
add.positional("text", "What to write down")
add.option("priority", choices: ["low", "high"], default: "low")
cli.command("list", "List the notes").int_option("limit", default: 10)

plant args = cli.parse_or_exit(os.args())
if plant sub = args.sub {
    if args.command == "add" {
        drop("adding {sub.str("text")} ({sub.str("priority")})")
    } else {
        drop("listing {sub.int("limit")}")
    }
}
```

`notes help add` and `notes add --help` show the subcommand's help.
`plum run . -- --help` in this package runs a demo (`example.plum`).

## Command line syntax

| Written | Means |
|---|---|
| `--name value`, `--name=value` | a long option and its value |
| `-n value`, `-nvalue`, `-n=value` | a short option and its value |
| `-abc` | the short flags `-a -b -c`; a value-taking one ends the bundle (`-vt3`) |
| `--flag`, `--no-flag` | turn a flag on, or off again |
| `--` | everything after it is positional |
| `-` | a positional argument (often "standard input") |
| `-5`, `-2.5` | negative numbers are values, unless a digit is a short option |

## API

### Declaring: `flags.new(name, about = "", version = "") -> Command`

Every method returns the `Command`, so declarations chain. Names are
letters, digits, `-` and `_`, starting with a letter; `short` is one
letter or digit. A mistake in the declarations (a name used twice, a
required positional after an optional one, ...) is a `ValueError`.

| Method | Declares | Read with |
|---|---|---|
| `flag(name, help, short, env, hidden)` | `--name` / `--no-name` | `bool(name)` |
| `count(name, help, short, hidden)` | `-v`, `-vv`, ... | `count(name)` |
| `option(name, help, short, default: str?, required, choices, value_name, env, hidden)` | text | `str(name)`, `get(name)` |
| `int_option(name, help, short, default: int?, required, value_name, env, hidden)` | a whole number | `int(name)` |
| `float_option(name, help, short, default: float?, required, value_name, env, hidden)` | a number | `float(name)` |
| `many(name, help, short, required, choices, value_name, hidden)` | a repeatable option | `list(name)` |
| `positional(name, help, required = good, default: str?, choices)` | the next positional argument | `str(name)`, `int(name)`, ... |
| `rest(name, help, required = bad)` | all positionals left (declare it last) | `list(name)` |
| `command(name, about) -> Command` | a subcommand: declare its arguments on the result | `args.command`, `args.sub` |

`env: "NAME"` reads the value from that environment variable when the
option isn't on the command line (for a flag, `1`, `true`, `yes` or `on`
turn it on). The command line wins over the environment, the environment
over the default. `Command` fields you may set: `about`, `version`,
`footer` (text at the end of the help) and `command_required` (default
`good` when there are subcommands).

A command can have positional arguments or subcommands, not both. In a
subcommand, the options of the commands above it are recognized too
(`git -v clone` and `git clone -v`).

### Parsing

| Call | |
|---|---|
| `cli.parse_or_exit(os.args()) -> Args` | for programs: prints help or the version and exits 0; prints a mistake to standard error and exits 2 |
| `cli.parse(args, env: map[str, str]? = none) -> Args` | throws a `FlagError`; `env` replaces the real environment (for tests) |
| `cli.help(path = "")`, `cli.usage(path = "")` | the help and usage text |
| `flags.error_report(e) -> str` | what `parse_or_exit` prints for a mistake |
| `flags.suggest(word, candidates) -> str?`, `flags.distance(a, b) -> int` | the suggestion logic, for your own "did you mean" |

A `FlagError` is an `Error` with `message`, `hint` (a suggestion, or
`""`), `exit_code` (2, or 0 for `--help`/`--version`, whose text is the
message) and `usage`.

### Reading: `Args`

| Method | |
|---|---|
| `str(name)`, `int(name)`, `float(name)` | the value (the last one given, else the default); a `ValueError` if there is none |
| `get(name) -> str?` | the value or none |
| `bool(name)`, `count(name)` | a flag |
| `list(name)` | every value given (or `[default]`) |
| `has(name)` | was it given (command line or environment), not just defaulted? |
| `command: str?`, `sub: Args?` | the subcommand chosen and its values |
| `record(name, value)`, `to_map()` | add a value yourself; every value by name |

Reading a name that wasn't declared is a `ValueError`: a typo in the
program, not on the command line.

## Limitations

- Long options must be written in full: `--verb` isn't taken for
  `--verbose` (it's suggested instead).
- Options can't take optional values (`--color[=WHEN]`); use an
  `option` with a default and `choices`.
- No generated shell completions or man pages.
- `int` and `float` read the value again each call; keep the result in a
  variable in hot loops.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
