# Changelog

## 1.0.0 - 2026-12-13

- First release: `Router` with `get`, `post`, `put`, `patch`, `delete`,
  `options`, `any`; `:param`, typed `:id<int>` (`int`, `alpha`, `alnum`,
  `slug`, `uuid`, `hex`), optional `:page?` and wildcard `*rest` parts;
  groups with prefixes and their own middleware; `404`, `405` with `Allow`,
  automatic `HEAD` and `OPTIONS`; errors as JSON through `HttpError` and
  `on_error`; `handle`, `middleware`, `server`, `start`, `listen`; helpers
  `param_int`, `query_int`, `json_body`, `require_fields`, `created`,
  `no_content`, `error_response`, `chain`.
