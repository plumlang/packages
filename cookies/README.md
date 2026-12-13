# cookies

HTTP cookies (RFC 6265) for [`net.http`](https://plum.elixpo.com): read the
`Cookie` header, write `Set-Cookie` headers with every attribute, read
`Set-Cookie` back on a client, and sign values so a client can't change
them.

## Install

```sh
plum add cookies
```

## Example

```plum
seed net.http
seed cookies

root SECRET = "change me: a long random secret"

plant app = http.server()
app.get("/", (req) => {
    plant theme = cookies.unsign(cookies.get(req, "theme") ?? "", SECRET) ?? "light"
    plant chosen = req.query.get("theme") ?? theme
    plant res = http.text("Your theme is {chosen}.\n")
    if chosen != theme {
        plant c = cookies.Cookie("theme", cookies.sign(chosen, SECRET), max_age: 30 * 86400, path: "/", http_only: good, same_site: "Lax")
        cookies.set(res, c)
    }
    return res
})
app.listen(8080)
```

Open `http://localhost:8080/?theme=dark`, then `http://localhost:8080/`:
the server remembers. Change the cookie in the browser and it is ignored.

## API

### Reading cookies on a server

| Call | |
|---|---|
| `cookies.all(req) -> map[str, str]` | every cookie of a request, by name |
| `cookies.get(req, name) -> str?` | one cookie, or `none` |
| `cookies.parse(header) -> map[str, str]` | a `Cookie` header's text (`a=1; b=2`); the first of two same names wins, quotes around a value are removed, pairs without `=` are skipped |

### Setting cookies

`Cookie(name, value, ...)` has every attribute as a named argument; an
attribute left at its default is left out:

| Field | Attribute | Default |
|---|---|---|
| `max_age: int` | `Max-Age` (seconds; 0 deletes) | `-1`, left out |
| `expires: float` | `Expires` (seconds since 1970, written as an HTTP date) | `-1.0`, left out |
| `domain: str` | `Domain` | `""` |
| `path: str` | `Path` | `""` |
| `secure: bool` | `Secure` | `bad` |
| `http_only: bool` | `HttpOnly` | `bad` |
| `same_site: str` | `SameSite`: `"Strict"`, `"Lax"` or `"None"` (any case) | `""` |
| `partitioned: bool` | `Partitioned` (CHIPS) | `bad` |

| Call | |
|---|---|
| `c.to_header() -> str` | the `Set-Cookie` value; throws `ValueError` if the cookie is invalid |
| `cookies.set(res, c) -> Response` | add a `Set-Cookie` header to a response (call it once per cookie) |
| `cookies.clear(res, name, path = "/", domain = "")` | delete a cookie in the browser: an empty value that has expired |
| `cookies.set_cookie_headers(res) -> list[str]` | the `Set-Cookie` values on a response |
| `cookies.check(c)` | throw a `ValueError` saying what is wrong, if anything |
| `cookies.is_valid_name(name)`, `cookies.is_valid_value(value)` | the character rules |

`check` refuses names that aren't HTTP tokens, values with spaces, `"`,
`,`, `;`, `\` or non-ASCII characters (encode those first, with
`url.encode` or `base64.encode_url`), `;` or control characters in
`domain` and `path`, `SameSite=None` or `Partitioned` without `Secure`,
and `__Secure-` / `__Host-` names that break their prefix's rules.

### Reading Set-Cookie on a client

| Call | |
|---|---|
| `cookies.parse_set_cookie(text) -> Cookie` | a `Set-Cookie` value as a `Cookie`; unknown attributes are ignored, an unreadable `Expires` is left out, a negative `Max-Age` becomes 0; `ValueError` without `name=value` |
| `cookies.is_expired(c, received, now = time.now()) -> bool` | has it expired? `Max-Age` counts from `received` |

### Signed values

| Call | |
|---|---|
| `cookies.sign(value, secret) -> str` | `value.SIGNATURE`: HMAC-SHA256 in URL-safe Base64 |
| `cookies.unsign(signed, secret, old_secrets = []) -> str?` | the value if the signature matches `secret` or one of `old_secrets` (for rotating secrets), else `none`; compared in constant time |
| `cookies.hmac_sha256(key, message) -> str` | the HMAC-SHA256 as 64 hex digits (checked against RFC 4231) |

Signing proves the server wrote the value; it doesn't hide it. Don't put
secrets in cookies.

## Limitations

- `net.http` keeps one value per header name. `cookies.set` writes the
  second and later cookies into the same header value, separated by a line
  break and `set-cookie: `, which the server sends as separate
  `Set-Cookie` lines; that is what browsers need. Set cookies only with
  `cookies.set`, and read them back with `set_cookie_headers`.
- On the client side, `http.get` keeps only the last `Set-Cookie` header of
  a response, so a client sees one cookie per response. There is no cookie
  jar.
- Values are not encoded or decoded for you.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
