# Changelog

## 1.0.0 - 2026-12-13

- First release: `middleware(Options)` answering preflights and adding
  `Access-Control-Allow-*` headers; exact, `*` and `https://*.example.com`
  origins plus an `allow_origin` function; credentials, allowed and exposed
  headers, max age, private network access; `Vary` kept correct; `preflight`,
  `apply`, `is_allowed` and `check` for use without the middleware.
