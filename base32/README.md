# base32

Base32 for Plumlang: bytes as text made of 32 symbols and back, as
RFC 4648 defines it, in the standard alphabet (`A-Z2-7`) and the
"extended hex" one (`0-9A-V`), plus Douglas Crockford's Base32 for bytes
and for numbers. Decoding checks everything and says where the text went
wrong.

## Install

```sh
plum add base32
```

## Example

```plum
seed base32
seed hex

drop(base32.encode("foobar"))                       # MZXW6YTBOI======
drop(base32.encode("foobar", padding: bad))         # MZXW6YTBOI
drop(base32.decode("mzxw6ytboi"))                   # foobar
drop(base32.encode_hex("foobar"))                   # CPNMUOJ1E8======
drop(base32.encode(hex.decode("00ff10")))           # AD7RA===
drop(base32.is_valid("MZXW6YTB0I"))                 # bad
drop(base32.encode_crockford_int(1234))             # 16J
drop(base32.encode_crockford_int(1234, checksum: good))  # 16JD
drop(base32.decode_crockford_int("16-j"))           # 1234

try {
    base32.decode("MZXW6Y!B")
} catch e: ValueError {
    drop(e.message)    # base32.decode: '!' at position 7 is not a Base32 symbol
}
```

Data is a `str` of bytes, like the standard `base64` and `hex` modules
use: any bytes, UTF-8 or not.

## API

| Name | What it does |
|---|---|
| `encode(data, padding = good) -> str` | Base32, standard alphabet (RFC 4648 section 6), `=`-padded to a multiple of 8 unless `padding` is bad |
| `decode(text) -> str` | standard Base32 back to bytes: either case, padding optional but checked when present |
| `is_valid(text) -> bool` | would `decode` accept it? |
| `encode_hex(data, padding = good) -> str` | Base32 in the extended hex alphabet (section 7), which sorts like the bytes |
| `decode_hex(text) -> str` | extended hex Base32 back to bytes |
| `encode_crockford(data) -> str` | Crockford's alphabet (no I, L, O, U), no padding |
| `decode_crockford(text) -> str` | either case; `I` and `L` read as `1`, `O` as `0`; hyphens ignored |
| `encode_crockford_int(n, checksum = bad) -> str` | a number of 0 or more, most significant symbol first; with `checksum`, Crockford's mod-37 check symbol at the end |
| `decode_crockford_int(text, checksum = bad) -> int` | a Crockford number back; a wrong check symbol is a `ValueError`, too large a number an `OverflowError` |
| `ALPHABET`, `HEX_ALPHABET`, `CROCKFORD_ALPHABET` | the three alphabets |

Every decoding error is a `ValueError` saying what is wrong: a character
outside the alphabet (with its position), a length no encoder makes
(1, 3 or 6 symbols in the last group), wrong padding, or bits set after
the end of the data in the last symbol.

## Limitations

- Decoding is strict: whitespace and line breaks are not skipped, and
  non-canonical trailing bits are refused (RFC 4648 section 3.5 allows
  either). Remove whitespace first if your input has it.
- The `z-base-32` and Geohash alphabets are not included.
- Text is handled in memory, a few bytes per input byte; fine for keys,
  tokens and identifiers, not meant for streaming large files.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
