# Changelog

## 1.0.0 - 2026-12-13

- First release: `Client` with retries on network errors and chosen
  statuses, exponential backoff with equal jitter, `Retry-After` (seconds
  or a date) with a cap, idempotent methods only unless an
  `Idempotency-Key` or `retry_all_methods`, per-try timeouts, a base URL,
  default headers and an `on_retry` hook; `get_json`, `post_json`,
  `put_json`, `patch_json`, `delete_json` with `StatusError`; `backoff`,
  `is_idempotent`, `parse_retry_after`.
