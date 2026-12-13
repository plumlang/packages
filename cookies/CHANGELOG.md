# Changelog

## 1.0.0 - 2026-12-13

- First release: `parse`, `all` and `get` for the `Cookie` header; `Cookie`
  with every `Set-Cookie` attribute and checks for invalid names, values and
  attribute combinations; `set`, `clear` and `set_cookie_headers` for
  responses (several cookies per response); `parse_set_cookie` and
  `is_expired` for clients; `sign`, `unsign` (with secret rotation) and
  `hmac_sha256`.
