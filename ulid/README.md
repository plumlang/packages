# ulid

[ULIDs](https://github.com/ulid/spec) for Plumlang: 128-bit identifiers
that sort by the time they were made. A ULID is a 48-bit timestamp in
milliseconds and 80 random bits, written as 26 characters of Crockford's
base32, like `01ARZ3NDEKTSV4RRFFQ69G5FAV`.

## Install

```sh
plum add ulid
```

## Example

```plum
seed ulid
seed time

plant id = ulid.generate()                    # 01JF... (26 characters)
drop(ulid.is_valid(id))                       # good
drop(time.format(ulid.seconds(id), utc: good)) # when it was made

plant gen = ulid.Generator()                  # strictly increasing
plant a = gen.next()
plant b = gen.next()
drop(a < b)                                   # good, even in the same millisecond

plant p = ulid.parse("01ARZ3NDEKTSV4RRFFQ69G5FAV")
drop(p.time)                                  # 1469922850259
drop(ulid.to_uuid("01ARZ3NDEKTSV4RRFFQ69G5FAV"))  # 01563e3a-b5d3-d676-4c61-efb99302bd5b
```

## API

| Name | What it does |
|---|---|
| `generate() -> str` | a new ULID for now, with 80 secure random bits |
| `generate_at(ms: int) -> str` | a new ULID for the time `ms` (milliseconds since 1970) |
| `Generator()` | makes strictly increasing ULIDs: `.next()`, `.next_at(ms)` |
| `increment(id: str) -> str` | the ULID right after `id` (same time, random part + 1); `OverflowError` at the end |
| `from_parts(ms: int, random_high: int, random_low: int) -> str` | the ULID with exactly these bits (the random part as two 40-bit halves) |
| `parse(text: str) -> Parts` | its `time`, `random_high` and `random_low`; `str(parts)` gives the ULID back |
| `timestamp(text: str) -> int` | its time in milliseconds since 1970-01-01 UTC |
| `seconds(text: str) -> float` | its time in seconds, as `time.now()` gives |
| `is_valid(text: str) -> bool` | is it a ULID? |
| `problem(text: str) -> str?` | why it isn't a ULID, or `none` |
| `normalize(text: str) -> str` | the ULID in capitals |
| `compare(a: str, b: str) -> int` | -1, 0 or 1, ignoring case |
| `to_uuid(text: str) -> str` | the same 128 bits as a UUID string |
| `from_uuid(text: str) -> str` | the ULID with a UUID's 128 bits |
| `now_ms() -> int` | the current time in milliseconds |
| `ALPHABET`, `MAX`, `MAX_TIME` | the base32 digits, the largest ULID, the largest time (2^48 - 1) |

Functions that read a ULID throw a `ValueError` that says what is wrong
when the text isn't one. Small letters are read as capitals; ULIDs are
always written in capitals.

### Monotonic generation

A `Generator` remembers the last ULID it made. In a new millisecond it
draws fresh random bits; in the same millisecond, or an earlier one if
the system clock went back, it keeps the previous time and adds one to
the random part, as the spec describes. So its ULIDs are strictly
increasing. After 2^80 ULIDs in one millisecond it would throw an
`OverflowError`.

### Randomness

The random bits come from `uuid.v4()`, which reads the system's secure
random source. A v4 UUID has 122 random bits; the package takes 80 of
them: hex digits 1 to 12, 14 to 16 and 18 to 22, skipping the version
digit (13th) and the variant digit (17th), which aren't random.

## Limitations

- Strict Crockford base32: the letters I, L, O and U are refused rather
  than read as 1, 1, 0 or a check symbol.
- `to_uuid` rewrites the bits only; the result isn't a UUID of any
  RFC 9562 version (use the standard `uuid.v7()` for time-ordered UUIDs).
- No binary (16-byte) form: Plumlang strings are text.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
