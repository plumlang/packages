# jsonpath

Query `Json` values with [JSONPath](https://www.rfc-editor.org/rfc/rfc9535),
the standard of RFC 9535: pick values out of a parsed JSON document with
an expression such as `$.store.book[?@.price < 10].title`, and get each
match's normalized path. It passes every case of the
[JSONPath Compliance Test Suite](https://github.com/jsonpath-standard/jsonpath-compliance-test-suite)
(683) except those for `match()` and `search()`, which need regular
expressions.

## Install

```sh
plum add jsonpath
```

## Example

```plum
seed json
seed jsonpath

plant store: Json = {"store": {"book": [{"title": "Sayings of the Century", "author": "Nigel Rees", "price": 8.95}, {"title": "Sword of Honour", "author": "Evelyn Waugh", "price": 12.99}, {"title": "Moby Dick", "author": "Herman Melville", "price": 8.99, "isbn": "0-553-21311-3"}], "bicycle": {"color": "red", "price": 399}}}

for author in jsonpath.query(store, "$..author") {
    drop(author.str() ?? "")
}
for node in jsonpath.nodes(store, "$.store.book[?@.price < 10].title") {
    drop(node)
}
drop(jsonpath.paths(store, "$..book[?@.isbn]"))
drop(json.stringify(jsonpath.first(store, "$.store.bicycle")))

plant cheap = jsonpath.compile("$..book[?@.price < $.limit].title")    # compile once, run often
drop(cheap.query({"limit": 10, "book": [{"title": "A", "price": 5}]}))
```

prints

```text
Nigel Rees
Evelyn Waugh
Herman Melville
$['store']['book'][0]['title'] = "Sayings of the Century"
$['store']['book'][2]['title'] = "Moby Dick"
["$['store']['book'][2]"]
{"color":"red","price":399}
["A"]
```

## API

| Name | What it does |
|---|---|
| `query(value: Json, path: str) -> list[Json]` | the values the query selects, in order |
| `nodes(value: Json, path: str) -> list[Node]` | the same, each as a `Node` with its normalized `path` and `value` |
| `paths(value: Json, path: str) -> list[str]` | the normalized paths alone, like `$['store']['book'][0]` |
| `first(value: Json, path: str) -> Json` | the first value selected, or null |
| `compile(path: str) -> JsonPath` | the query read once; it has `query`, `nodes`, `paths`, `first` and `is_singular()` |
| `problem(path: str) -> str?`, `is_valid(path: str) -> bool` | why a query can't be read, or `none` |
| `normalized_path(parts: list[Json]) -> str` | the normalized path for member names and indexes |

An invalid query throws a `ParseError` that names the character where
it goes wrong: `$[01]` gives "jsonpath: at character 3: an integer
can't have a leading zero".

### Syntax

| Query | Selects |
|---|---|
| `$` | the whole value |
| `.name`, `['name']`, `["name"]` | an object's member (quoted names take JSON escapes) |
| `[2]`, `[-1]` | an array item; negative counts from the end |
| `[start:end:step]` | a slice, as in Python: `[1:3]`, `[::-1]`, `[-2:]` |
| `*`, `.*`, `[*]` | every member or item |
| `..name`, `..*`, `..[0]` | the same, at any depth below |
| `[a, b]` | several selectors at once: `['x', 'y']`, `[0, -1]` |
| `[?filter]` | the members or items for which the filter holds |

Filters use `@` for the item being tested and `$` for the whole value:
existence (`?@.isbn`), comparisons `== != < <= > >=` between queries
that select at most one node and literals (numbers, strings, `true`,
`false`, `null`), `&&`, `||`, `!` and parentheses, and the functions
`length(x)` (characters, items or members), `count(query)` and
`value(query)`. Comparisons follow the RFC: a missing value equals only
another missing value, `<` compares only two numbers or two strings,
and `1 == 1.0`.

## Limitations

- No `match()` or `search()`: Plumlang 2.3 has no regular expressions,
  so a query using them throws a `ValueError`.
- Object members are visited in the order the `Json` object keeps
  (the order they were parsed or added in); RFC 9535 leaves that order
  open, so other implementations may list `..` and `*` results in
  another order.
- Integers in queries are limited to ±(2^53 − 1), as the RFC requires.
- Older, pre-RFC JSONPath dialects (script expressions `(...)`,
  `?(...)` with JavaScript, `$..book.length`) aren't supported.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
