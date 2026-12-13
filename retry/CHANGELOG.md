# Changelog

## Unreleased

- Docs: the module's example defines the `fetch_page` it retries (an
  `http.get` that throws on a 5xx reply), so it compiles (#17).

## 1.0.0

- First release: `Policy` (attempts, exponential backoff, cap, jitter,
  time budget, `retry_on`, `on_retry`), `RetryError`, `run`, `run_str`,
  `run_int`, `run_float`, `run_json`, `only` and `except_for`.
