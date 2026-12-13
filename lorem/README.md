# lorem

Lorem ipsum placeholder text for Plumlang: words, sentences, paragraphs,
titles, and text that fits a length. It uses a small random number
generator of its own, so the same `variant` gives the same text on every
run and every machine: good for tests, fixtures, mock-ups and
screenshots that shouldn't change.

## Install

```sh
plum add lorem
```

## Example

```plum
seed lorem

drop(lorem.words(3, variant: 7))   # esse cillum facilisis
drop(lorem.title())                # In Ut Accumsan Fermentum
drop(lorem.text(60))               # Ut accumsan fermentum integer ligula turpis lacinia.
drop(lorem.paragraphs(2)[0])       # Lorem ipsum dolor sit amet, consectetur adipiscing elit, ...

plant g = lorem.Generator(42)      # a stream: each call gives new text
drop(g.sentence())
drop(g.sentence())
```

## API

The functions make a fresh generator for `variant` (default 0) each
call, so they give the same text every time:

| Name | What it gives |
|---|---|
| `words(count: int, variant: int = 0) -> str` | `count` words in small letters |
| `sentence(variant: int = 0) -> str` | a sentence of 6 to 14 words |
| `sentences(count: int, variant: int = 0) -> str` | `count` sentences |
| `paragraph(variant: int = 0) -> str` | 3 to 6 sentences |
| `paragraphs(count: int, variant: int = 0, classic: bool = good) -> list[str]` | `count` paragraphs, the first starting "Lorem ipsum dolor sit amet..." unless `classic` is bad |
| `title(count: int = 4, variant: int = 0) -> str` | capitalized words |
| `text(length: int, variant: int = 0) -> str` | at most `length` characters, ending with a full stop |
| `CLASSIC` | the classic first sentence |
| `WORDS` | the 179 words the text is made of |

`Generator(variant: int = 0)` keeps going where it left off:

| Method | What it gives |
|---|---|
| `word() -> str`, `words(count) -> str` | words, never the same one twice in a row |
| `sentence(min_words: int = 6, max_words: int = 14) -> str` | a sentence, with a comma now and then |
| `sentences(count) -> str` | |
| `paragraph(min_sentences: int = 3, max_sentences: int = 6) -> str` | |
| `paragraphs(count, classic: bool = bad) -> list[str]` | |
| `title(count: int = 4) -> str` | |
| `text(length) -> str` | |
| `number(low: int, high: int) -> int` | a whole number from `low` to `high` |

Negative counts and impossible ranges throw a `ValueError`.

## Limitations

- The generator is Park and Miller's "minimal standard" (a Lehmer
  generator modulo 2^31 - 1): fine for placeholder text, not for
  anything that must be unpredictable or statistically strong.
- Latin-looking words only; no other languages, HTML or Markdown output.
- The text for a variant is fixed within a major version: a change to it
  is a breaking change.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
