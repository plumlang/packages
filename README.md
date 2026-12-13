# Plumlang packages

Packages for [Plumlang](https://github.com/plumlang/plumlang), kept by the
Plumlang project and published on [Orchard](https://github.com/plumlang/registry),
Plumlang's package registry. Each top-level directory is one package, with
its own `plum.toml`, tests, README and version, released and published on
its own.

```sh
plum add slugify
```

## Packages

| Package | What it does |
|---|---|
| [ansi](ansi/) | Terminal colours and styles with ANSI escape codes: 16, 256 and true colours, bold and friends, `NO_COLOR` and `FORCE_COLOR`, strip and visible width. |
| [ascii-chart](ascii-chart/) | Line charts with a labelled y axis (one or several series, NAN as a gap) and sparklines, in the terminal from lists of numbers. |
| [base32](base32/) | Base32 encoding (RFC 4648): the standard and extended hex alphabets, and Crockford's for bytes and numbers. |
| [base58](base58/) | Base58 and Base58Check encoding in the Bitcoin, Flickr and Ripple alphabets. |
| [bloom-filter](bloom-filter/) | Bloom filters: sized from expected items and false-positive rate, SHA-256 double hashing, union and intersection, and a text form to save and load. |
| [colour](colour/) | Colours: hex, RGB, HSL and HSV, CSS colour strings and the 148 named colours, lighten, mix and invert, WCAG contrast ratios. |
| [config](config/) | Layered configuration: defaults, then a TOML or JSON file, then environment variables with a prefix; typed getters with clear missing-key and wrong-type errors. |
| [cookies](cookies/) | HTTP cookies for `net.http`: read the `Cookie` header, write `Set-Cookie` with every attribute, parse `Set-Cookie`, and sign values with HMAC-SHA256. |
| [cors](cors/) | Cross-origin resource sharing (CORS) middleware for `net.http`: allowed origins with wildcards, preflight requests, credentials, exposed headers and max age. |
| [cron](cron/) | Cron expressions: parse the five fields (ranges, steps, lists, names, macros) and find the next run times, in UTC or a fixed offset. |
| [events](events/) | An event emitter: `on`, `once`, `off`, `on_any` and `emit` with plain-data payloads, error collection, and safe changes during an emit. |
| [expect](expect/) | Fluent assertions for `plum test`: equal, contains, close to, throws, matches a regex, with messages that show where values differ. |
| [figlet](figlet/) | ASCII-art banners: two built-in fonts covering all printable ASCII, and FIGlet .flf fonts with full width, kerning and smushing like the figlet program. |
| [flags](flags/) | Declarative command-line parsing: flags, typed options with defaults and env fallbacks, positionals, subcommands, generated `--help` and `--version`, and errors that suggest what you meant. |
| [frontmatter](frontmatter/) | Split YAML (a documented subset), TOML or JSON front matter from Markdown documents, read it as Json, and write it back. |
| [fsm](fsm/) | Finite state machines: states, events, guarded transitions, enter, exit and transition hooks, history with undo, invalid-transition errors, and Graphviz output. |
| [fuzzy](fuzzy/) | Fuzzy string matching: Levenshtein and Damerau (OSA) distances, Jaro and Jaro-Winkler similarity, and ranked fuzzy search with did-you-mean suggestions. |
| [graph](graph/) | Directed and undirected graphs: BFS, DFS, shortest and cheapest paths (Dijkstra), topological sort, cycle detection, connected and strongly connected components, DOT output. |
| [hashids](hashids/) | Hashids: short, non-sequential ids from integers and back, with salt, minimum length and alphabet, matching the reference implementations. |
| [heap](heap/) | Binary heaps and priority queues: min, max or custom order, heapify in O(n), push, pop, peek, n smallest and largest, and a stable priority queue. |
| [http-retry](http-retry/) | An HTTP client on `net.http` that retries: exponential backoff with jitter, `Retry-After`, idempotent methods only, timeouts, a base URL and default headers, and JSON in and out. |
| [humanize](humanize/) | Numbers, sizes and times for people: 1.2 MB, 1,234,567, 5.6M, 1 hour and 2 minutes, 3 minutes ago, 21st, and parsing sizes like 10 KiB back to bytes. |
| [inflect](inflect/) | English inflection: plurals and singulars of nouns, a/an, ordinals (21st, twenty-first), numbers in words, and camelCase, snake_case, kebab-case and Title Case conversions. |
| [jsonpath](jsonpath/) | JSONPath (RFC 9535) queries over Json values: names, indexes, slices, wildcards, descendants, filters with comparisons and length/count/value, and normalized paths. |
| [jsonschema](jsonschema/) | Validate Json values against JSON Schema (drafts 4 to 2020-12: types, properties, items, enum, bounds, combinators, local $ref), with JSON-pointer error paths. |
| [logger](logger/) | Structured logging: levels, fields, child loggers, text (logfmt) or JSON lines, to standard error, a file, memory or a sink of your own. |
| [lorem](lorem/) | Lorem ipsum placeholder text: words, sentences, paragraphs, titles and text of a given length, the same for the same variant on every run and machine. |
| [lru-cache](lru-cache/) | A bounded least-recently-used cache from str keys to Json values, with constant-time operations and hit, miss and eviction counts. |
| [matrix](matrix/) | Dense float matrices and vectors: arithmetic, transpose, determinant, inverse, rank, powers and solving linear systems with partial pivoting. |
| [money](money/) | Exact money in minor units with ISO 4217 currencies: add, scale with explicit rounding, allocate and split without losing a cent, and format as each currency is written. |
| [mustache](mustache/) | Mustache templates: escaped and raw variables, sections, inverted sections, comments, partials and set delimiters, passing the official spec's cases. |
| [progress](progress/) | Progress bars and spinners for terminals, with rate and time left; plain milestone lines when the output isn't a terminal. |
| [prompt](prompt/) | Ask questions on the terminal: text with defaults and validation, yes/no, a choice from a list, several choices, numbers in a range; asks again on a bad answer. |
| [qrcode](qrcode/) | QR codes in byte mode: all four error-correction levels, versions 1 to 40, standard mask selection, rendered as terminal text (full or half blocks) or SVG. |
| [quickcheck](quickcheck/) | Property-based testing for `plum test`: generators for ints, floats, strings, lists and records, shrinking of failing cases, reproducible seeds. |
| [rate-limit](rate-limit/) | Token-bucket rate limiting per key (client address, API key, user), with `net.http` middleware that answers 429 with `Retry-After` and `RateLimit` headers. |
| [retry](retry/) | Retry a failing call with exponential backoff and jitter: max attempts, max delay, a time budget, which errors to retry, and a hook for logging. |
| [roman](roman/) | Roman numerals: encode and decode 1 to 3999, with validation that says what is wrong. |
| [router](router/) | Express-style routing for `net.http`: typed, optional and wildcard parameters, groups with their own middleware, 404 and 405 with `Allow`, errors as JSON, and JSON API helpers. |
| [slugify](slugify/) | Text to URL slugs: lowercase ASCII words joined by `-`, accents folded. |
| [snapshot](snapshot/) | Snapshot testing for `plum test`: the first run stores the output, later runs compare and show a line diff; `UPDATE_SNAPSHOTS=1` accepts changes. |
| [static-files](static-files/) | Serve a folder over `net.http` safely: no path traversal or dotfiles, content types, `ETag` and 304, Range requests, `Cache-Control`, `index.html` and single-page-app fallback. |
| [table](table/) | Render rows as aligned text tables: box-drawing, ASCII and Markdown borders, per-column alignment, wrapping to a width, colour-aware. |
| [trie](trie/) | A prefix tree of words: insert, lookup, remove, prefix search, counting and weighted autocomplete. |
| [ulid](ulid/) | ULIDs: sortable 128-bit identifiers in Crockford base32, with secure randomness, a monotonic generator, parsing, timestamps and UUID conversion. |
| [validate](validate/) | Check emails, URLs, IPv4 and IPv6 addresses, host names, UUIDs and ISO 8601 dates and times, with the reason when one is wrong. |

Each one is listed at `https://plum.elixpo.com/packages/NAME/` once
published. `tools/check.sh` fails if this table misses a package.

## Layout

```text
slugify/
  plum.toml          name = "slugify", version, entry, repository = this repository
  slugify.plum       the package
  slugify_test.plum  its tests (plum test)
  README.md          shown on its Orchard page
  LICENSE            a copy of ./LICENSE, so the bundle carries it
tools/
  check.sh           every package's checks, as CI runs them
  release.sh         tag a package and open its publish request
```

The packages must work with the latest **released** `plum` (2.4.0 now):
Orchard builds them with it, and CI checks them with it.

## Adding a package

1. Make a directory named after the package (a free name on Orchard:
   lowercase letters, digits and `-`). In it, a `plum.toml`:

   ```toml
   [package]
   name = "NAME"
   version = "0.1.0"
   entry = "NAME.plum"
   description = "One line on what it does"
   license = "Apache-2.0"
   authors = ["Elixpo <hello@elixpo.com>"]
   repository = "https://github.com/plumlang/packages"
   keywords = ["..."]
   plum = ">=2.3"
   ```

   then the code, tests in `*_test.plum` files, a `README.md`, and a copy
   of `LICENSE` (`cp LICENSE NAME/`).
2. Add a row for it to the table above.
3. Run the checks with the released `plum`: `sh tools/check.sh NAME`
   (`plum check` on its entry and lib, `plum fmt --check`, `plum test`,
   `plum package`).
4. Open a pull request; CI runs the same checks on every package.

## Releasing and publishing

A package's releases are tags named `NAME-vVERSION`, like
`slugify-v1.0.0`; each package has its own. To release one, raise
`version` in its `plum.toml`, merge that to `main`, then, on an up to date
`main`:

```sh
sh tools/release.sh NAME
```

It reads the version from `NAME/plum.toml`; refuses if the working tree
isn't clean, if `HEAD` isn't `origin/main`, if the tag exists, or if the
package's checks fail; then creates and pushes the tag `NAME-vVERSION`,
and opens the publish request on plumlang/registry with `gh issue create`,
naming the package, this repository, the tag and the directory `NAME`.
`sh tools/release.sh --link NAME` prints the request's link instead, to
open in a browser. (`plum publish`, run in the package's directory, prints
the same link in plum releases after 2.3.0.)

Orchard's publish workflow then checks out the tag, runs `plum package` in
the package's directory, checks the name, the owner (the request's author)
and that the version is new and higher, publishes the bundle it built and
the index, and replies on the request. Nothing is uploaded: what people
install is exactly what is in this repository at the tag. A published
version never changes; fix a mistake with a higher version, and yank the
bad one with the registry's "Yank a version" form.

## Licence

Apache-2.0 ([LICENSE](LICENSE)); the Plumlang name and marks are not
licensed by it ([NOTICE](NOTICE)). Contributions are under the same terms;
sign off your commits (`git commit -s`).

---

An [Elixpo](https://elixpo.com) project.
