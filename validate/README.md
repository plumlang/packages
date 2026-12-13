# validate

Check the text formats programs meet every day: email addresses, URLs,
IPv4 and IPv6 addresses, host names, UUIDs, and ISO 8601 dates and
times. Every check can tell you *why* a value is wrong, in a sentence
you can show to a user.

## Install

```sh
plum add validate
```

## Example

```plum
seed validate

drop(validate.is_email("ada@example.com"))           # good
drop(validate.email_problem("ada..b@example.com"))    # the part before '@' has '..'
drop(validate.ipv4_problem("10.0.0.256"))             # part 4, '256', is more than 255
drop(validate.is_ipv6("::ffff:192.0.2.1"))            # good
drop(validate.date_problem("2023-02-29"))             # the day 29 is not from 1 to 28 (the days in 2023-02)
drop(validate.is_datetime("2024-02-29T13:45:00Z"))    # good
drop(validate.url_problem("ftp://example.com"))       # the scheme 'ftp' isn't one of http, https
drop(validate.problem("uuid", "123e4567-e89b-12d3-a456-426614174000") ?? "valid")   # valid
```

## API

Each `*_problem` function gives `none` for a valid value, or the reason
it isn't one; each `is_*` function gives just the `bool`.

| Name | Accepts |
|---|---|
| `email_problem(text, require_tld: bool = good)`, `is_email` | `local@domain`: a dot-atom or quoted local part of at most 64 characters, a host-name domain or an address literal (`[192.0.2.1]`, `[IPv6:2001:db8::1]`), 254 characters in all; unless `require_tld` is bad, a domain with a non-numeric top-level label |
| `url_problem(text, schemes: list[str] = ["http", "https"])`, `is_url` | an absolute URL with one of `schemes` (any scheme for `[]`), `//`, and a valid host name, IPv4 address or `[IPv6]` address; port 1 to 65535 |
| `ipv4_problem(text)`, `is_ipv4` | four decimal numbers 0 to 255, no leading zeros |
| `ipv6_problem(text)`, `is_ipv6` | the RFC 4291 text forms, with `::` and an embedded IPv4 address |
| `ip_problem(text)`, `is_ip` | either of the two above |
| `hostname_problem(text)`, `is_hostname` | an RFC 1123 host name: labels of 1 to 63 letters, digits and `-`, 253 characters at most, one final dot allowed |
| `uuid_problem(text)`, `is_uuid` | 8-4-4-4-12 hex digits, either case, any version |
| `date_problem(text)`, `is_date` | `YYYY-MM-DD`, a day that exists (leap years included) |
| `time_problem(text, require_offset: bool = bad)`, `is_time` | `HH:MM`, `HH:MM:SS` or `HH:MM:SS.fff`, then optionally `Z` or `±HH:MM`; second 60 only at 23:59 |
| `datetime_problem(text, require_offset: bool = bad)`, `is_datetime` | a date, `T` (or `t` or a space), and a time |
| `problem(format, text)`, `is_valid(format, text)` | any of the above by name, with their defaults; `ValueError` for an unknown name |
| `FORMATS` | the names: email, url, ipv4, ipv6, ip, hostname, uuid, date, time, datetime |
| `is_leap_year(year)`, `days_in_month(year, month)` | Gregorian calendar helpers |

## Limitations

- Email: no comments, folding white space or obsolete forms of RFC 5322,
  and no internationalized (RFC 6531, non-ASCII) addresses. A valid
  address may still not exist: only sending mail proves that.
- Host names and URL hosts must be ASCII; give internationalized names
  in Punycode (`xn--...`).
- IPv6 zone ids (`fe80::1%eth0`) and prefix lengths (`/64`) are refused.
- Dates and times: only the extended calendar forms above. Week dates
  (`2024-W09-4`), ordinal dates (`2024-060`), the basic form without
  separators (`20240229`), `24:00`, durations and intervals are not
  accepted. Years are 0000 to 9999.
- URL hosts are checked as written: `http://1.2.3/` and `http://0x7f.1/`
  are refused, though browsers read them as IPv4 addresses. Paths,
  queries and fragments are not checked beyond what `url.parse` reads.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
