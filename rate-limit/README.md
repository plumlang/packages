# rate-limit

Token-bucket rate limiting per key (a client's address, an API key, a
user), with middleware for `net.http` that answers `429 Too Many Requests`
with `Retry-After` and `RateLimit-*` headers.

Each key has a bucket of `burst` tokens that refills at `rate` tokens a
second. A request takes a token; with none left it is refused and told how
long to wait. So `per_minute(60, burst: 10)` allows 10 requests at once,
then one a second.

## Install

```sh
plum add rate-limit
```

## Example

```plum
seed net.http
seed rate_limit

plant app = http.server()
app.use(rate_limit.middleware(rate_limit.per_minute(60, burst: 10)))
app.get("/", (req) => http.text("Hello!\n"))
app.listen(8080)
```

Without a server:

```plum
seed rate_limit

plant logins = rate_limit.per_hour(5)
plant d = logins.take("ada@example.com")
if not d.allowed {
    drop("too many tries: wait {d.retry_after:.0} s")
}
```

## API

### Limiter

| Call | |
|---|---|
| `rate_limit.per_second(count, burst = count)`, `per_minute(...)`, `per_hour(...)` | a `Limiter` |
| `Limiter(rate, burst, clock = time.clock, max_keys = 100000)` | `rate` tokens a second, buckets of `burst`; `clock` can be replaced in tests |
| `l.take(key, cost = 1) -> Decision` | take `cost` tokens if the bucket has them |
| `l.peek(key, cost = 1) -> Decision` | what `take` would decide, taking nothing |
| `l.reset(key)`, `l.clear()` | a full bucket for one key, or for all |
| `l.size() -> int` | how many keys have a bucket |
| `l.prune()` | forget buckets that are full again (done by itself when `max_keys` is reached; then the oldest keys go) |

`take` and `peek` throw a `ValueError` for a rate of 0 or less, a burst
below 1, or a cost above `burst` (it could never be allowed).

A `Decision` has `allowed`, `limit` (the burst), `remaining` (whole
tokens left), `retry_after` (seconds until it would be allowed, 0 if it
is) and `reset_after` (seconds until the bucket is full).

### Middleware

`rate_limit.middleware(limiter, options = Options())` for `app.use`.

| `Options` field | Default | |
|---|---|---|
| `key: (Request) -> str` | `client_address` | the bucket a request counts against |
| `cost: (Request) -> int` | 1 | tokens a request takes |
| `skip: (Request) -> bool` | never | requests that aren't limited |
| `refuse: (Request, Decision) -> Response` | `too_many` | the answer to a refused request |
| `headers: bool` | `good` | add `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset` to every response |

A refused request always gets `Retry-After` (whole seconds, at least 1).

| Call | |
|---|---|
| `rate_limit.client_address(req) -> str` | the client's address without the port (`"203.0.113.7"`, `"::1"`) |
| `rate_limit.forwarded_address(req) -> str` | the first `X-Forwarded-For` address, else the client's; only behind a proxy you trust |
| `rate_limit.headers_for(decision) -> map[str, str]` | the headers the middleware adds |
| `rate_limit.too_many(req, decision) -> Response` | the default `429` |

## Limitations

- Buckets live in the program's memory: each server process limits on its
  own, and restarting forgets them.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
