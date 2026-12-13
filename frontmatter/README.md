# frontmatter

Split the front matter from a Markdown document (or any text file) and
read it as a `Json` map: YAML between `---` lines, TOML between `+++`
lines, or a JSON object, the three forms static site generators such as
Jekyll, Hugo and Eleventy use. It can also write a document back.

## Install

```sh
plum add frontmatter
```

## Example

```plum
seed frontmatter

plant doc = frontmatter.parse("---\ntitle: Plums in winter\ntags: [garden, fruit]\ndraft: false\n---\n# Plums\n")
drop(doc.format)                            # yaml
drop(doc.get("title").str() ?? "")          # Plums in winter
drop(doc.get("tags").at(1).str() ?? "")     # fruit
drop(doc.get("draft").bool() ?? good)       # bad
drop(doc.body)                              # # Plums
drop(frontmatter.strip("+++\nx = 1\n+++\nBody"))    # Body

plant data: Json = {"title": "Hello", "tags": ["a", "b"]}
drop(frontmatter.render(data, "Text\n"))
```

The last line prints:

```text
---
title: Hello
tags:
- a
- b
---
Text
```

## API

| Name | What it does |
|---|---|
| `parse(text: str) -> Document` | the front matter, read, and the body; `ParseError` naming the line when it can't be read |
| `strip(text: str) -> str` | the body alone; the front matter isn't read, so it needn't be valid |
| `detect(text: str) -> str` | "yaml", "toml", "json", or "" for no front matter |
| `has_front_matter(text: str) -> bool` | does the text start with front matter? |
| `render(data: Json, body: str, format: str = "yaml") -> str` | a document with `data` as front matter in "yaml", "toml" or "json" |
| `parse_yaml(text: str) -> Json` | the YAML subset below, read as a map |
| `stringify_yaml(data: Json) -> str` | a map as YAML that `parse_yaml` reads back the same |

`Document` has `format` ("" when there is no front matter), `data` (a
map; empty without front matter), `body`, `matter` (the front matter as
written), `body_line` (the line `body` starts on, from 1),
`has_matter()` and `get(key) -> Json`.

The delimiters: `---` on the first line, closed by `---` or `...`; `+++`
closed by `+++`; or `{` starting the first line, a JSON object that ends
its line. A byte order mark is skipped, and `\r\n` line endings are
read.

### The YAML subset

Front matter is short and simple, so this package reads the part of
YAML 1.2 that front matter uses, without a full YAML parser:

- A map of `key: value` lines at the top. Keys are plain or quoted.
- Nested maps and lists by indentation with spaces: `key:` followed by
  more-indented `k: v` lines or `- item` lines (which may also sit at
  the key's own indentation), and lists of maps (`- name: Ada` with
  more keys below).
- Values: `null`, `~` or nothing; `true` / `false` (also `True`,
  `FALSE`); integers; floats (`1.5`, `1e3`, `.5`); double-quoted strings
  with escapes (`\n`, `\t`, `\"`, `\\`, `\uXXXX`, ...); single-quoted
  strings (`''` for a quote); and plain text. Dates and versions such as
  `2024-01-15` and `1.0.0` stay text.
- Flow collections on one line: `[a, "b", 3]`, `{k: v}`, nested.
- Block scalars: `|` (keep line breaks) and `>` (fold lines), each
  with `-` (strip the final break) or `+` (keep the trailing blank
  lines).
- Comments: `#` lines, and ` #` after a value.

Anything else is a `ParseError` that names the line: anchors and aliases
(`&a`, `*a`), tags (`!x`), plain or quoted values that continue on the
next line, flow collections over several lines, complex keys (`? `),
tabs for indentation, several documents, and duplicate keys.

## Limitations

- YAML is the subset above, not all of YAML 1.2. Quote a value if it
  starts with `&`, `*`, `!`, `@`, `` ` `` or `%`.
- `.inf`, `.nan`, hex and octal numbers (`0x1F`, `0o17`) are read as
  text, not numbers; an integer too large for an `int` becomes a float.
- `render` writes YAML with block lists and double-quoted strings where
  needed; comments and the original layout aren't kept.
- TOML line numbers in errors count from the line after `+++`.
- Other delimiters (such as `;;;`) aren't recognised.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
