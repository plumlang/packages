# Changelog

## 1.1.0 - unreleased (waiting for Plumlang 2.4.0)

- Needs Plumlang 2.4 (`plum = ">=2.4"`). `set` adds each cookie as a
  `Set-Cookie` header of its own with `net.http`'s new `res.add_header`.
  1.0 joined the cookies into one header value with a line break, which
  Plumlang 2.4 refuses (it rejects CR and LF in header values, against
  header injection), so with 1.0 on Plumlang 2.4 a response that sets two
  cookies is answered with a 500.
- `set_cookie_headers` reads `res.headers_all("set-cookie")`, so it works
  on a client's response too, with every cookie the server set.
- New `received(res)`: the cookies of a client's response, as `Cookie`s.

## 1.0.0 - 2026-12-13

- First release: `parse`, `all` and `get` for the `Cookie` header; `Cookie`
  with every `Set-Cookie` attribute and checks for invalid names, values and
  attribute combinations; `set`, `clear` and `set_cookie_headers` for
  responses (several cookies per response); `parse_set_cookie` and
  `is_expired` for clients; `sign`, `unsign` (with secret rotation) and
  `hmac_sha256`.
