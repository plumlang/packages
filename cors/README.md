# cors

Cross-origin resource sharing (CORS) middleware for `net.http` servers. It
answers the browser's preflight `OPTIONS` requests and adds the
`Access-Control-Allow-*` headers to responses, so pages on other origins
can call your API.

## Install

```sh
plum add cors
```

## Example

```plum
seed net.http
seed cors

plant app = http.server()
app.use(cors.middleware(cors.Options(
    origins: ["https://app.example.com", "https://*.example.com"],
    credentials: good,
    expose_headers: ["x-total-count"],
    max_age: 600,
)))
app.get("/api/items", (req) => http.json(["plum", "pear"]).with_header("x-total-count", "2"))
app.listen(8080)
```

With no options, `cors.middleware()` lets every origin read every
response (`Access-Control-Allow-Origin: *`), without cookies.

## API

### Options

| Field | Default | |
|---|---|---|
| `origins: list[str]` | `["*"]` | exact origins (`"https://app.example.com"`, compared ignoring case), `"*"` for any, `"https://*.example.com"` for subdomains (not `example.com` itself), `"null"` |
| `allow_origin: (str) -> bool` | refuses | asked about origins `origins` doesn't list, e.g. `(o) => o.starts_with("http://localhost:")` |
| `methods: list[str]` | GET, HEAD, PUT, PATCH, POST, DELETE | `Access-Control-Allow-Methods` |
| `allow_headers: list[str]` | `[]` | `Access-Control-Allow-Headers`; empty allows the headers the preflight asks for |
| `expose_headers: list[str]` | `[]` | `Access-Control-Expose-Headers`: response headers the page may read |
| `credentials: bool` | `bad` | `Access-Control-Allow-Credentials: true` (cookies, HTTP auth); needs listed origins |
| `max_age: int` | `-1` | `Access-Control-Max-Age` in seconds; below 0 leaves it out |
| `private_network: bool` | `bad` | allow private network access preflights |
| `preflight_status: int` | `204` | the status of preflight answers |

### Functions

| Call | |
|---|---|
| `cors.middleware(options = Options())` | middleware for `app.use`; `ValueError` for options `check` refuses |
| `cors.check(options)` | a `ValueError` for `credentials` with `"*"` (browsers refuse it), or an origin that isn't `scheme://host[:port]` |
| `cors.is_allowed(origin, options) -> bool` | may this origin read responses? |
| `cors.is_preflight(req) -> bool` | `OPTIONS` with `Origin` and `Access-Control-Request-Method` |
| `cors.preflight(req, options) -> Response` | the answer to a preflight |
| `cors.apply(req, res, options) -> Response` | `res` with the CORS headers for `req` |
| `cors.add_to_list(header, value) -> str` | add a value to a comma-separated header such as `Vary` |

How it answers:

- An allowed origin gets its own origin back in
  `Access-Control-Allow-Origin` (or `*` when `origins` has `"*"` and
  credentials are off), and `Vary: Origin` is added whenever the answer
  depends on the origin, so caches keep the answers apart.
- A request from an origin that isn't allowed still runs; it just gets no
  CORS headers, so the browser hides the response from the page. CORS is
  not access control: check permissions in the handlers.
- A preflight is answered by the middleware and never reaches the routes.

## Limitations

- When a handler throws, `net.http` answers 500 without the CORS headers,
  so the page sees a CORS error rather than the 500. Catch errors in your
  handlers (or in a middleware inside this one) to return them readably.
- `origins` patterns are exact or `*.` wildcards; for anything else use
  `allow_origin`.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
