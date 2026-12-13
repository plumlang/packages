# Changelog

## 1.0.0 - 2026-12-13

- First release: `Limiter` (token bucket per key) with `take`, `peek`,
  `reset`, `prune` and a cap on keys; `per_second`, `per_minute`,
  `per_hour`; `middleware` with key, cost, skip and refusal options, `429`
  with `Retry-After` and `RateLimit-*` headers; `client_address` and
  `forwarded_address`.
