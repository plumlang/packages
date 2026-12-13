# progress

Progress bars and spinners for command-line programs. On a terminal the
line is redrawn in place; when the output is a pipe, a log file or CI, it
prints a plain line at each 10% instead, so logs stay readable.

## Install

```sh
plum add progress
```

## Example

```plum
seed time
seed progress

plant bar = progress.bar(60, label: "Copying", width: 24)
for i in 0..60 {
    time.sleep(0.02)
    bar.tick()
}
bar.finish()

plant s = progress.spinner("Waiting for the network")
s.start()                 # animates by itself while the program waits
time.sleep(1.0)
s.finish("Connected")
```

On a terminal:

```text
Copying ████████████████████████ 100% 60/60 50.4/s in 1.2s
✔ Connected
```

Piped (`plum run app.plum 2>&1 | cat`):

```text
Copying ░░░░░░░░░░░░░░░░░░░░░░░░   1% 1/60
Copying ██░░░░░░░░░░░░░░░░░░░░░░  10% 6/60
Copying ████░░░░░░░░░░░░░░░░░░░░  20% 12/60 54.2/s ETA 0.9s
...
Copying ████████████████████████ 100% 60/60 50.4/s in 1.2s
Waiting for the network...
✔ Connected
```

`plum run .` in this package runs a demo (`example.plum`).

## API

### Bars

| Call | |
|---|---|
| `progress.bar(total, label = "", width = 30) -> Bar` | a bar on standard error; `total` 0 or less for an unknown total (it then counts) |
| `bar.tick(n = 1)`, `bar.set(n)` | move on, or set the steps done; redraws at most every `interval` seconds |
| `bar.set_label(text)` | change the label (the current step's name) |
| `bar.finish(message = "")` | draw it one last time, with the time taken, and end the line |
| `bar.render() -> str` | the line as it would be drawn now |
| `bar.fraction()`, `bar.rate()`, `bar.eta() -> float?`, `bar.elapsed()` | the numbers behind it (the rate and time left show once 0.2 s have passed) |
| `progress.render_bar(current, total, width, style = blocks()) -> str` | just the bar |
| `progress.blocks()`, `progress.ascii()` | `██████░░░░` or `[=====>    ]`; or make a `BarStyle(done, head, todo, left, right)` |

`Bar` fields you may set: `label`, `width`, `style`, `show_rate`,
`show_eta`, `interval` (0.05 s), `tty`, `out` (where text goes, a `(str)
-> none`) and `clock` (a `() -> float`, for tests).

### Spinners

| Call | |
|---|---|
| `progress.spinner(label = "", frames = DOTS) -> Spinner` | a spinner on standard error |
| `s.tick(label: str? = none)` | show the next frame (and a new label) |
| `s.start()` | animate by itself in a task, every `interval` (0.08 s) |
| `s.finish(message = "", symbol = "✔")`, `s.fail(message = "")` | replace it with a final line (`✘` for `fail`) |
| `s.stop()` | erase it, leaving nothing |
| `progress.DOTS`, `progress.LINE`, `progress.ELLIPSIS`, `progress.frames(name)` | animations: `⠋⠙⠹`, `-\|/`, `...` |

A spinner started with `start` moves while the program waits (on the
network, files, `time.sleep`, channels): Plumlang's tasks share one
thread. A long computation that never waits holds it still; call `tick()`
in the loop instead.

### Terminal or not

`progress.is_tty()` decides once, for standard error: `PROGRESS=plain` or
`PROGRESS=tty` if set; else plain when `CI` is set or `TERM=dumb`; else
whether standard error is a terminal. `progress.set_tty(on)` decides for
the rest of the program. Each bar and spinner also has a `tty` field.

Plain output: a bar prints a line when it starts, at each 10% and when it
finishes (with an unknown total: at 1, 10, 100, ...); a spinner prints its
label when it starts and when the label changes, and its final line.

### Formatting

`progress.format_duration(seconds)` gives `"0.4s"`, `"42s"`, `"3m05s"`,
`"2h01m"`; `progress.format_rate(per_second)` gives `"12.5/s"`,
`"3.2k/s"`, `"2.5M/s"`.

## Limitations

- Terminal detection asks the shell (`[ -t 2 ]`), since the standard
  library has no `isatty` yet: one small process, the first time. On
  Windows, only Windows Terminal and ConEmu are taken as terminals (or
  `PROGRESS=tty`).
- The terminal's width isn't known, so a long label can wrap the line;
  keep labels short or set `width`.
- One bar at a time: there are no multi-line or nested bars, and text
  printed while a bar is drawn on a terminal lands on the bar's line
  (call `finish` first).

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
