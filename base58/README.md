# base58

Base58 for Plumlang: bytes as text without the easily confused characters
`0`, `O`, `I` and `l`, as Bitcoin addresses, IPFS identifiers and many
keys and tokens write them, and Base58Check, which adds a 4-byte
checksum so a mistyped string is caught. The Bitcoin, Flickr and Ripple
alphabets are built in.

## Install

```sh
plum add base58
```

## Example

```plum
seed base58
seed hex

drop(base58.encode("Hello World!"))                # 2NEpo7TZRRrLZSi2U
drop(base58.decode("2NEpo7TZRRrLZSi2U"))           # Hello World!
drop(base58.encode(hex.decode("0000287fb4cd")))    # 11233QC4
drop(base58.encode("Hello World!", "flickr"))      # 2nePN7syqqRkyrH2t

plant payload = hex.decode("00010966776006953d5567439e5e39f86a0d273bee")
plant address = base58.encode_check(payload)
drop(address)                                      # 16UwLL9Risc3QfPqBUvKofHmBQ7wMtjvM
drop(hex.encode(base58.decode_check(address)))     # 00010966776006953d5567439e5e39f86a0d273bee
drop(base58.is_valid_check("16UwLL9Risc3QfPqBUvKofHmBQ7wMtjvN"))  # bad
```

Data is a `str` of bytes, like the standard `base64` and `hex` modules
use: any bytes, UTF-8 or not.

## API

`alphabet` is `"bitcoin"` (the default), `"flickr"`, `"ripple"`, or any
58 different characters.

| Name | What it does |
|---|---|
| `encode(data, alphabet = "bitcoin") -> str` | the bytes as Base58; each leading zero byte becomes one leading `1` (the alphabet's first symbol) |
| `decode(text, alphabet = "bitcoin") -> str` | Base58 back to bytes; `ValueError` naming the position of a bad character |
| `is_valid(text, alphabet = "bitcoin") -> bool` | is every character in the alphabet? |
| `checksum(data) -> str` | the first 4 bytes of SHA-256 of SHA-256 of `data` |
| `encode_check(data, alphabet = "bitcoin") -> str` | Base58Check: `data` and its checksum as Base58 (for an address, `data` starts with the version byte) |
| `decode_check(text, alphabet = "bitcoin") -> str` | the data back, without the checksum; `ValueError` if the checksum doesn't match |
| `is_valid_check(text, alphabet = "bitcoin") -> bool` | would `decode_check` accept it? |
| `BITCOIN`, `FLICKR`, `RIPPLE` | the alphabets' characters |

## Limitations

- Encoding and decoding take time growing with the square of the length,
  like every Base58 codec: fine for keys, hashes and addresses (up to a
  few kilobytes), not for large data.
- It encodes bytes; it doesn't know the meaning of version bytes (which
  network an address is for) or check address lengths. Bech32
  (`bc1...`) addresses are a different encoding and are not handled.
- Whitespace is not skipped when decoding.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
