# static-files

Serve a folder over `net.http`, safely: nothing outside the folder is ever
read, hidden files stay hidden, and responses carry a content type, an
`ETag` (so browsers get `304 Not Modified`), `Cache-Control` and byte
ranges.

## Install

```sh
plum add static-files
```

## Example

```plum
seed net.http
seed static_files

plant app = http.server()
app.use(static_files.middleware("/", "public", static_files.Options(max_age: 3600)))
app.get("/api/health", (req) => http.json({"ok": good}))
app.listen(8080)
```

`GET /` serves `public/index.html`, `GET /css/site.css` serves
`public/css/site.css`; paths with no file go on to the routes. For a
single-page app, add `fallback: "index.html"`: paths without an extension
that match no file serve the app.

## API

| Call | |
|---|---|
| `static_files.middleware(prefix, dir, options = Options())` | middleware for `app.use`: serves `GET`/`HEAD` under `prefix` (`"/"`, `"/static"`) from `dir`; anything it has no file for goes on to the routes |
| `static_files.handler(dir, prefix = "", options = Options())` | a `(Request) -> Response` handler that serves the request's path less `prefix` |
| `static_files.serve(dir, url_path, req, options = Options()) -> Response` | the response for one path |
| `static_files.resolve(dir, url_path, dotfiles = bad) -> str?` | the file a path names, or `none` if the path is unsafe |
| `static_files.safe_parts(url_path, dotfiles = bad) -> list[str]?` | the checked parts of a path |
| `static_files.content_type(name, extra = {:}) -> str` | the type for a file name |
| `static_files.etag_of(content) -> str` | the `ETag` of some content |
| `static_files.matches_etag(if_none_match, etag) -> bool` | does an `If-None-Match` header match? |
| `static_files.parse_range(header, size) -> ByteRange?` | the one byte range a `Range` header asks for |
| `static_files.byte_slice(data, start, end) -> str` | bytes `start` to `end` (both included) of a string |

### Options

| Field | Default | |
|---|---|---|
| `index: str` | `"index.html"` | what a directory serves; `""` for nothing (there are no listings) |
| `dotfiles: bool` | `bad` | serve names starting with `.` |
| `etag: bool` | `good` | send `ETag`, answer `If-None-Match` with `304` |
| `max_age: int` | `-1` | `Cache-Control: public, max-age=N`; below 0 sends `no-cache` (browsers revalidate with the `ETag`) |
| `immutable: bool` | `bad` | add `immutable` to `Cache-Control` |
| `fallback: str` | `""` | a file to serve for extensionless paths that match nothing |
| `redirect_dirs: bool` | `good` | `/docs` redirects (301) to `/docs/` when it is a directory |
| `ranges: bool` | `good` | answer `Range: bytes=...` with `206` (or `416`) |
| `types: map[str, str]` | `{:}` | more content types by extension, or replacements |

### Safety

The path is percent-decoded once, split on `/`, and refused (404) if any
part is `.` or `..`, has a `\`, a NUL or a `:`, or starts with `.` (unless
`dotfiles`). So `/../secret`, `/%2e%2e/secret`, `/..%5csecret` and
`/c:/windows` never leave the folder. Responses carry
`X-Content-Type-Options: nosniff`.

## Limitations

- No `Last-Modified` / `If-Modified-Since`: plum 2.3.0's `fs` can't read a
  file's modification time. The `ETag` (a SHA-256 of the content) does the
  same job, at the cost of reading and hashing the file on each request.
- Files are read whole into memory (net.http bodies are limited to 16 MB),
  and a range request reads the whole file too.
- Only one range per request; several ranges get the whole file.
- Symbolic links inside the folder are followed: don't put links to
  outside places in a served folder.
- No compression (`Content-Encoding`).

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
