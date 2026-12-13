# hashids

[Hashids](https://hashids.org) for Plumlang: turn integers into short,
unique, non-sequential ids like `laHquq`, and back. Give it your own salt,
a minimum length and an alphabet. The ids are the same ones the reference
implementations (hashids.js, Python `hashids` 1.3) make for the same
settings, so ids can be shared with programs in other languages.

## Install

```sh
plum add hashids
```

## Example

```plum
seed hashids

plant h = hashids.Hashids("this is my salt")
drop(h.encode([1, 2, 3]))            # laHquq
drop(h.decode("laHquq"))             # [1, 2, 3]
drop(h.encode_one(12345))            # NkK9
drop(h.decode_one("NkK9") ?? -1)     # 12345

plant padded = hashids.Hashids("this is my salt", 8)
drop(padded.encode([1]))             # gB0NV05e

plant hex_ids = hashids.Hashids("", 0, "0123456789abcdef")
drop(hex_ids.encode([1234567]))      # 488adb6

plant h2 = hashids.Hashids()
drop(h2.encode_hex("507f1f77bcf86cd799439011"))   # y42LW46J9luq3Xq9XMly
```

## API

| Name | What it does |
|---|---|
| `Hashids(salt: str = "", min_length: int = 0, alphabet: str = ALPHABET)` | an encoder; `ValueError` for fewer than 16 distinct characters in `alphabet` or a negative `min_length` |
| `h.encode(numbers: list[int]) -> str` | the id of the numbers (each 0 or more); `""` for `[]`; `ValueError` for a negative number |
| `h.decode(id: str) -> list[int]` | the numbers, or `[]` if `id` isn't one this encoder makes |
| `h.encode_one(n: int) -> str` | `encode([n])` |
| `h.decode_one(id: str) -> int?` | the one number in `id`, or `none` |
| `h.encode_hex(hex: str) -> str` | a hexadecimal string's id, as the reference's `encode_hex` (12 digits per number); `ValueError` on a non-hex digit |
| `h.decode_hex(id: str) -> str` | the hex string (small letters) back, or `""` |
| `ALPHABET` | the default alphabet, `a`–`z`, `A`–`Z`, `1`–`9`, `0` |
| `MIN_ALPHABET_LENGTH` | 16 |

`decode` checks its answer by encoding it again, so an id made with
another salt, alphabet or minimum length gives `[]` rather than wrong
numbers.

## Limitations

- Numbers are Plumlang `int`s: 0 to 9223372036854775807. A longer id
  whose number would not fit decodes to `[]`.
- Hashids are not encryption. With the salt known, or enough ids to work
  from, the numbers can be recovered; don't use them for secrets or
  access control.
- The alphabet is taken character by character; as in the Python
  reference (and unlike hashids.js), spaces are allowed in it.
- This is the original Hashids algorithm, not its successor Sqids, whose
  ids are different.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
