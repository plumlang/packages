# cron

Cron expressions for Plumlang: read the five fields of a crontab line
and find when it next runs. Ranges, steps, lists, month and weekday
names, `@daily`-style macros and Vixie cron's day-of-month / day-of-week
rule, with errors that say which field is wrong.

## Install

```sh
plum add cron
```

## Example

```plum
seed cron
seed time

plant s = cron.parse("*/15 9-17 * * MON-FRI")     # every 15 minutes, office hours
for t in s.next_n(time.now(), 3) {
    drop(time.format(t, utc: good))
}

drop(cron.matches("0 0 * * *", cron.timestamp(2026, 12, 13)))   # good
plant leap = cron.next("0 0 29 2 *", cron.timestamp(2026, 1, 1))
drop(time.format(leap, utc: good))                # 2028-02-29 00:00:00

plant india = cron.parse("0 9 * * *", offset_minutes: 330)   # 09:00 at UTC+05:30
drop(time.format(india.next(time.now()), "%H:%M", utc: good)) # 03:30

drop(cron.problem("0 0 30 2 *") ?? "fine")
# cron: '0 0 30 2 *' never runs: none of its days of the month are in its months
```

## Expressions

```text
┌───────── minute        0-59
│ ┌─────── hour          0-23
│ │ ┌───── day of month  1-31
│ │ │ ┌─── month         1-12 or JAN-DEC
│ │ │ │ ┌─ day of week   0-7 or SUN-SAT (0 and 7 are Sunday)
* * * * *
```

| Form | Means |
|---|---|
| `*` | every value |
| `5` | just 5 |
| `1-5`, `MON-FRI` | a range, both ends included |
| `*/15` | every 15th value from the first (0, 15, 30, 45) |
| `1-30/10`, `10/20` | every 10th from 1 to 30; every 20th from 10 to the end |
| `1,15,30`, `JAN,JUL` | a list of any of the above |
| `@hourly` | `0 * * * *` |
| `@daily`, `@midnight` | `0 0 * * *` |
| `@weekly` | `0 0 * * 0` |
| `@monthly` | `0 0 1 * *` |
| `@yearly`, `@annually` | `0 0 1 1 *` |

Names and macros are read in either case. As in Vixie cron (and cronie
and most Linux crons), when both the day of month and the day of week
are restricted, a day matches if **either** does: `0 12 1 * MON` runs on
the 1st and on every Monday. When either of those fields starts with `*`
(including `*/2`), a day must match both.

## API

| Name | What it does |
|---|---|
| `parse(expression: str, offset_minutes: int = 0) -> Schedule` | read an expression; `ValueError` saying why if it is wrong or never runs |
| `is_valid(expression: str) -> bool` | would `parse` accept it? |
| `problem(expression: str) -> str?` | why `parse` refuses it, or `none` |
| `next(expression: str, t: float) -> float` | the first run after `t`, in UTC |
| `next_n(expression: str, t: float, n: int) -> list[float]` | the next `n` runs after `t` |
| `matches(expression: str, t: float) -> bool` | does it run in the minute holding `t`? |
| `timestamp(year, month, day, hour = 0, minute = 0, second = 0) -> float` | seconds since 1970 for a UTC date and time |
| `days_from_civil(year, month, day) -> int`, `civil_from_days(days) -> list[int]` | dates to days since 1970 and back |
| `weekday(days: int) -> int` | 0 (Sunday) to 6 for a day number |
| `is_leap_year(year) -> bool`, `days_in_month(year, month) -> int` | the Gregorian calendar |

A `Schedule` has the fields `expression`, `minutes`, `hours`, `days`,
`months`, `weekdays` (0-6, Sunday 0) and `offset_minutes`, and:

| Method | What it does |
|---|---|
| `next(t: float) -> float` | the first run strictly after `t`, at the start of a minute |
| `next_n(t: float, n: int) -> list[float]` | the next `n` runs |
| `between(start: float, end: float, limit: int = 1000) -> list[float]` | the runs after `start`, up to and including `end` |
| `matches(t: float) -> bool` | does it run in the minute holding `t`? |

Times are seconds since 1970-01-01 00:00 UTC, as `time.now()` gives and
`time.format` takes. Times before 1970 work too.

## Limitations

- Five fields only: no seconds or years field, and no Quartz syntax
  (`?`, `L`, `W`, `#`), which `parse` refuses by name.
- Time zones are a fixed offset from UTC (`offset_minutes`, up to 18
  hours either way): no daylight saving rules or zone names. Plumlang
  2.3 has no time zone database.
- `@reboot` has no next run time and is refused.
- An expression that can never run (`0 0 30 2 *`, `0 0 31 4 *`) is a
  parse error rather than a schedule whose `next` never ends.
- The calendar helpers are here because Plumlang 2.3's `time` module
  can't build a time from a date; a `datetime` module is planned.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
