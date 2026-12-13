# prompt

Ask questions on the terminal and get checked answers: text with
defaults and validation, yes or no, a choice from a list, several
choices, and numbers in a range. A bad answer gets a short message and
the question again.

## Install

```sh
plum add prompt
```

## Example

```plum
seed prompt

try {
    plant name = prompt.ask("Your name", default: "Ada", validate: prompt.min_length(2))
    if prompt.confirm("Plant a tree, {name}?", default: good) {
        plant tree_kind = prompt.choice("Which tree?", ["plum", "damson", "greengage"], default: 0)
        plant count = prompt.integer("How many?", min: 1, max: 10)
        drop("{name} plants {count} {tree_kind} trees.")
    }
} catch e: prompt.PromptError {
    drop("Goodbye.")      # the input ended (Ctrl-D)
}
```

```text
Your name [Ada]: Grace
Plant a tree, Grace? [Y/n] y
Which tree?
 *1) plum
  2) damson
  3) greengage
Choose 1-3 [1]: dam
How many? (1-10): lots
  ✘ Please give a whole number.
How many? (1-10): 3
Grace plants 3 damson trees.
```

`plum run .` in this package runs this demo (`example.plum`).

## API

The functions read standard input and write the questions to standard
output.

| Call | Gives |
|---|---|
| `ask(question, default: str? = none, validate = ok) -> str` | text; an empty answer takes `default`. The answer keeps its spaces, except at the end |
| `confirm(question, default: bool? = none) -> bool` | `y`, `yes`, `n`, `no` in any case; shows `[Y/n]`, `[y/N]` or `[y/n]` |
| `choice(question, options, default: int? = none) -> str` | one option, by number, by name or by the start of just one name, in any case |
| `choice_index(...) -> int` | the same, as a 0-based index |
| `choices(question, options, defaults: list[int] = [], required = bad) -> list[str]` | several: `1,3`, `plum damson`, or `all` |
| `choices_index(...) -> list[int]` | the same, as indexes in the options' order |
| `integer(question, default: int? = none, min: int? = none, max: int? = none) -> int` | a whole number (`1_000` too) in the range |
| `number(question, default: float? = none, min: float? = none, max: float? = none) -> float` | a number (`2.5`, `-1e3`) in the range |

Defaults for `choice` and `choices` are 0-based indexes; the default is
marked with `*` in the list.

### Validation

`validate` is a `(str) -> str` that gives `""` for a good answer, or the
message to show:

| Check | |
|---|---|
| `prompt.ok` | anything (the default) |
| `prompt.not_empty` | not empty or only spaces |
| `prompt.min_length(n)`, `prompt.max_length(n)` | length in characters |
| `prompt.one_of(list)` | exactly one of the list |
| `prompt.all_of([checks])` | every check, the first failure's message |

Your own is any function: `(s) => if s.contains("@") { "" } else { "Please give an email address." }`.

### Errors

A `PromptError` is thrown when the input ends (Ctrl-D, or piped input
runs out) and when `attempts` bad answers were given. Asking about
nothing (`choice` with no options) or a default that isn't an option is a
`ValueError`.

### For tests: `Prompter`

The functions above use a `Prompter` on standard input and output. Make
your own to answer from a list and see what was asked:

```plum
seed prompt

tree Script {
    answers: list[str]
    next: int = 0
    written: list[str] = []
    branch read() -> str? {
        if self.next >= len(self.answers) {
            return none
        }
        self.next += 1
        return self.answers[self.next - 1]
    }
}

plant s = Script(["", "plum"])
plant p = prompt.Prompter()
p.input = () => s.read()
p.output = (text) => {
    s.written.push(text)
}
p.attempts = 3                       # give up after 3 bad answers (0: never)
drop(p.ask("Tree", validate: prompt.not_empty), s.written)
```

`Prompter` has the same methods as the module's functions, and the fields
`input`, `output`, `attempts` (0) and `error_mark` (`"  ✘ "`).

## Limitations

- No hidden input for passwords: the standard library can't turn the
  terminal's echo off yet.
- Lines are read whole: no arrow-key menus, editing beyond what the
  terminal gives, or completion.
- The questions go to standard output; a program whose output is piped
  elsewhere should use a `Prompter` writing to standard error.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
