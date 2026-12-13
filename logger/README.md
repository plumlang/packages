# logger

Structured logging for Plumlang: records with a time, a level, a message
and fields, written as text lines (logfmt-style `key=value`) or JSON
lines, to standard error, standard output, a file, memory, or a sink of
your own.

A standard `log` module is planned for Plumlang 2.5. Until then this
package fills the gap; when `log` arrives, prefer it for new code.

## Install

```sh
plum add logger
```

## Example

```plum
seed logger
seed os

plant log = logger.Logger(level: logger.parse_level(os.env("LOG_LEVEL") ?? "info"))
log.info("server started", {"port": 8080, "env": "dev"})
# 2026-12-13T10:00:00.123Z INFO  server started port=8080 env=dev

plant req = log.named("http").with({"request_id": "a1b2"})
req.warn("slow request", {"path": "/search", "ms": 1250})
# 2026-12-13T10:00:00.124Z WARN  [http] slow request request_id=a1b2 path=/search ms=1250

log.debug("not written: below the logger's level")

try {
    int("forty-two")
} catch e {
    log.exception("bad input", e)
    # ... ERROR bad input error="int(\"forty-two\"): not a whole number" error_type=ParseError
}

# JSON lines to stdout, for log collectors
plant jlog = logger.Logger(format: logger.Format.Json, sink: logger.StdoutSink())
jlog.info("user login", {"user": "ada", "admin": bad})
# {"time":"2026-12-13T10:00:00.125Z","level":"info","msg":"user login","user":"ada","admin":false}
```

## API

### Logger

`logger.Logger(...)`, every field optional:

| Field | Default | Meaning |
|---|---|---|
| `level: Level` | `Level.Info` | the least important level written |
| `format: Format` | `Format.Text` | `Text` or `Json` lines |
| `sink: Sink` | `StderrSink()` | where lines go |
| `name: str` | "" | written as `[name]` (text) or `"logger"` (JSON) |
| `timestamps: bool` | good | write the time |
| `utc: bool` | good | UTC with a `Z`, or local time |
| `color: bool` | bad | colour the level (ANSI), for terminals |
| `clock: () -> float` | `time.now` | for tests |

| Method | What it does |
|---|---|
| `trace`, `debug`, `info`, `warn`, `error` `(message: str, fields: Json = none)` | write a record at that level; `fields` is a map of plain data |
| `log(level, message, fields = none)` | the same with the level as a value |
| `exception(message, e: Error, fields = none)` | an error record with `error` and `error_type` fields |
| `enabled(level) -> bool` | would a record at `level` be written? |
| `with(fields: Json) -> Logger` | a child logger adding these fields to every record |
| `named(name: str) -> Logger` | a child logger named `name` (or `parent.name`) |
| `fields() -> map[str, Json]` | the fields added to every record |

Child loggers share the parent's sink, and copy its level, format and
fields as they are when made. Fields given to a call win over bound ones.

Text lines are `TIME LEVEL [name] message key=value ...`: values with
spaces, `=` or quotes are JSON-quoted, lists and maps are JSON, `none` is
`null`, and a message's line breaks are written as `\n` so a record is
always one line. JSON lines put `time`, `level`, `logger` and `msg` first;
a field with one of those names is written as `fields.NAME`. NAN and
infinities, which JSON can't hold, are written as the text `"nan"`,
`"inf"` and `"-inf"`.

### Levels, formats and sinks

| Name | What it is |
|---|---|
| `Level` | `Trace`, `Debug`, `Info`, `Warn`, `Error`, and `Off` (write nothing) |
| `Format` | `Text` or `Json` |
| `Sink` | a trait with `write(line: str)`: implement it to send lines anywhere |
| `StderrSink()`, `StdoutSink()` | the standard streams |
| `FileSink(path)` | appends to a file, making it if needed |
| `MemorySink(limit: int = 0)` | keeps `lines` in memory (the last `limit`, if set); `clear()` |
| `MultiSink(sinks)` | writes to every sink in the list |

### Functions

| Name | What it does |
|---|---|
| `parse_level(text) -> Level` | "debug", "WARN", "warning", "err", "off", ...; `ValueError` otherwise |
| `level_name(level) -> str`, `level_rank(level) -> int` | "warn"; 0 (Trace) to 5 (Off) |
| `format_time(t: float, utc = good) -> str` | `2026-12-13T10:00:00.123Z` |
| `to_stderr(level = Level.Info) -> Logger` | a text logger on standard error |
| `to_file(path, level = Level.Info, format = Format.Json) -> Logger` | a logger appending to a file |

## Limitations

- `FileSink` opens and appends to the file for each line: simple and safe
  when a program crashes, but not for very high volumes. There is no log
  rotation.
- Local times have no UTC offset written (Plumlang 2.3's `time.format`
  has no `%z`); use UTC (the default) when logs are compared across
  machines.
- Tasks share nothing, so each task needs its own logger; their lines go
  to the same stream or file and are not interleaved within a line.
- Records are formatted on the calling task, synchronously.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
