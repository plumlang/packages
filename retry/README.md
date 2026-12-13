# retry

Retry a call that fails now and then (a network request, a busy file, a
service starting up) with exponential backoff and jitter, for Plumlang.

## Install

```sh
plum add retry
```

## Example

```plum
seed retry

plant tries = 0

branch flaky_fetch() -> str {
    tries += 1
    if tries < 3 {
        throw IOError("connection reset (try {tries})")
    }
    return "page body"
}

plant policy = retry.Policy(
    max_attempts: 5,
    initial_delay: 0.01,
    max_delay: 1.0,
    retry_on: retry.only(["IOError", "NetError"]),
    on_retry: (attempt, e, wait) => drop("attempt {attempt} failed: {e.message}; waiting {wait:.3} s"),
)
drop(retry.run_str(() => flaky_fetch(), policy))   # page body, after two retries

try {
    retry.run(() => {
        throw IOError("still down")
    }, retry.Policy(max_attempts: 2, initial_delay: 0.01))
} catch e: retry.RetryError {
    drop(e.attempts, e.last.message)               # 2 still down
}
```

## API

### Policy

`retry.Policy(...)` says how to retry. Every field has a default; name the
ones you change.

| Field | Default | Meaning |
|---|---|---|
| `max_attempts: int` | 5 | attempts in all, the first one included |
| `initial_delay: float` | 0.1 | seconds before the first retry |
| `multiplier: float` | 2.0 | each delay is this times the one before (1.0: constant) |
| `max_delay: float` | 30.0 | the longest single wait |
| `jitter: Jitter` | `Jitter.Full` | `Off`, `Full`, `Equal` or `Decorrelated` |
| `max_elapsed: float` | 0.0 | give up rather than wait past this many seconds from the start (0: no limit) |
| `retry_on: (Error) -> bool` | every error | which errors get another attempt; others are thrown at once, unchanged |
| `on_retry: (int, Error, float) -> none` | nothing | called before each wait with the failed attempt's number, its error and the wait |
| `sleep`, `random`, `clock` | `time.sleep`, `math.random`, `time.clock` | replaceable for tests |

The backoff delay before retry *n* is `initial_delay * multiplier ** (n - 1)`,
capped at `max_delay`. Jitter then makes it random, so that many clients
don't retry in lockstep (the strategies are the ones in the AWS
Architecture Blog's "Exponential Backoff And Jitter"):

| Jitter | Wait |
|---|---|
| `Off` | exactly the backoff delay |
| `Full` | random from 0 to the backoff delay |
| `Equal` | half the backoff delay plus a random part up to the other half |
| `Decorrelated` | random from `initial_delay` to 3 × the previous wait, capped |

| Method | What it does |
|---|---|
| `run(f: () -> none)` | call `f` until it returns without an error |
| `backoff(retry: int) -> float` | the delay before retry `retry`, without jitter |
| `delay(retry: int, previous: float = 0.0) -> float` | the same with jitter |
| `schedule() -> list[float]` | every backoff delay the policy would use |
| `validate()` | `ValueError` if a field is out of range (`run` calls it) |

### Functions

| Name | What it does |
|---|---|
| `run(f: () -> none, policy: Policy = Policy())` | retry `f` |
| `run_str(f: () -> str, policy = Policy()) -> str` | retry `f` and give its result; also `run_int`, `run_float`, `run_json` |
| `only(names: list[str]) -> (Error) -> bool` | a `retry_on` for errors of these trees (`type_of` names) |
| `except_for(names: list[str]) -> (Error) -> bool` | a `retry_on` for every error but these |

When the attempts or the time run out, `run` throws a `RetryError` (an
`Error`) with `attempts`, `elapsed` (seconds) and `last`, the last
attempt's error. An error `retry_on` turns down is thrown as it is.

## Limitations

- Plumlang 2.3 has no generic functions, so results come back through
  `run_str`, `run_int`, `run_float` and `run_json`; for anything else, set a
  variable of the enclosing function inside the lambda passed to `run`.
- `only` and `except_for` match a tree's exact name: an error tree that
  extends `NetError` isn't matched by `"NetError"`; list it as well, or
  write your own `retry_on` with `is`.
- A slow attempt isn't interrupted: `max_elapsed` is checked between
  attempts, so a call that hangs still hangs. Give the call its own
  timeout (most of `net` takes one).
- `sleep` pauses only the current task, so other tasks keep running while
  one waits to retry.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
