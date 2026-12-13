# http-retry

An HTTP client on `net.http` that tries again: exponential backoff with
jitter, `Retry-After`, retries only for requests that are safe to repeat,
a time limit per try, a base URL and default headers, and JSON in and out.

## Install

```sh
plum add http-retry
```

## Example

```plum
seed http_retry

branch report(a: http_retry.Attempt) {
    drop("retrying: {a}")
}

plant api = http_retry.Client(
    base_url: "https://api.github.com",
    headers: {"user-agent": "my-plum-app"},
    retries: 4,
    timeout: 5.0,
    on_retry: report,
)
plant repo = api.get_json("/repos/plumlang/plumlang")
drop(repo.get("full_name").str() ?? "?", repo.get("stargazers_count").int() ?? 0)
```

When the network stumbles or the server answers 503, it prints something
like `retrying: GET https://api.github.com/repos/plumlang/plumlang: try 1
failed (503), next in 0.19 s` and tries again.

## API

### Client

| Field | Default | |
|---|---|---|
| `base_url: str` | `""` | put before paths that aren't whole URLs |
| `headers: map[str, str]` | `{:}` | sent with every request; a request's own headers win |
| `retries: int` | `3` | tries after the first |
| `base_delay: float` | `0.25` | the first delay in seconds; it doubles each try |
| `max_delay: float` | `8.0` | the longest delay |
| `max_retry_after: float` | `60.0` | wait as long as `Retry-After` says up to this; a longer wait returns the response at once |
| `timeout: float` | `10.0` | seconds each try may take |
| `jitter: bool` | `good` | randomise each delay between half and all of it |
| `retry_statuses: list[int]` | 408, 425, 429, 500, 502, 503, 504 | statuses to retry |
| `retry_all_methods: bool` | `bad` | retry `POST` and `PATCH` without an `Idempotency-Key` |
| `verify: bool`, `ca_file: str` | `good`, `""` | HTTPS certificate checks, as in `net.http` |
| `sleep: (float) -> none` | `time.sleep` | how to wait (tests replace it) |
| `on_retry: (Attempt) -> none` | nothing | called before each retry |

| Method | |
|---|---|
| `request(method, path, body = "", headers = {:}) -> Response` | send, retrying as set; returns the last response whatever its status |
| `get(path, headers)`, `head`, `delete` | |
| `post(path, body, content_type = "text/plain; charset=utf-8", headers)`, `put`, `patch` | |
| `json_request(method, path, value = none, headers) -> Json` | send `value` as JSON, read JSON back |
| `get_json(path)`, `post_json(path, value)`, `put_json`, `patch_json`, `delete_json` | |
| `url_for(path) -> str` | the URL a path goes to |

What is retried:

- a `NetError` (the server can't be reached, the connection breaks, the
  time limit runs out), and a status in `retry_statuses`;
- only for `GET`, `HEAD`, `OPTIONS`, `PUT`, `DELETE`, `TRACE`, or a
  request with an `Idempotency-Key` header, unless `retry_all_methods`.

After the last try, a `NetError` is thrown and a response is returned. A
bad URL is a `ValueError` at once.

The JSON helpers send `Accept: application/json` (and the body with
`Content-Type: application/json`), and throw a `StatusError` (with
`status`, `body` and `url`) for a status that isn't 2xx, a `ParseError`
for a body that isn't JSON; an empty body is null.

An `Attempt` (what `on_retry` gets) has `number`, `status` (0 for a
`NetError`), `error`, `delay`, `method` and `url`, and prints as one line.

### Functions

| Call | |
|---|---|
| `http_retry.backoff(attempt, base, max, jitter = good) -> float` | the delay after try `attempt` |
| `http_retry.is_idempotent(method, headers = {:}) -> bool` | may it be retried? |
| `http_retry.parse_retry_after(value, now = time.now()) -> float?` | a `Retry-After` header in seconds |

## Limitations

- `timeout` is per try; there is no overall deadline (the most a call can
  take is about `(retries + 1) * timeout` plus the delays).
- Responses are read whole (`net.http` reads bodies into memory).
- `net.http` keeps one value per response header.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
