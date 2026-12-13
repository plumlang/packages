# router

Express- and Sinatra-style routing for `net.http`: typed, optional and
wildcard parameters, groups with their own prefix and middleware, `404`
and `405` (with `Allow`) answers, automatic `HEAD` and `OPTIONS`, errors
as JSON, and helpers for JSON APIs.

`net.http`'s own server already matches `/users/:id`; this package adds
everything around it that a real API needs.

## Install

```sh
plum add router
```

## Example

```plum
seed net.http
seed router

tree Notes {
    items: map[int, str] = {:}
    next_id: int = 1
}

plant notes = Notes()
plant r = router.Router()

r.use((req, next) => {
    plant res = next(req)
    drop("{req.method} {req.path} -> {res.status}")
    return res
})

r.group("/api/notes", (api) => {
    api.get("/:id<int>", (req) => {
        plant id = router.param_int(req, "id")
        plant text = notes.items.get(id)
        if text == none {
            throw router.HttpError("no note {id}", 404)
        }
        return http.json({"id": id, "text": text ?? ""})
    })
    api.post("/", (req) => {
        plant body = router.json_body(req)
        router.require_fields(body, ["text"])
        plant id = notes.next_id
        notes.next_id += 1
        notes.items[id] = body.get("text").str() ?? ""
        return router.created({"id": id}, location: "/api/notes/{id}")
    })
})

r.listen(8080)
```

```sh
curl -X POST -H 'content-type: application/json' -d '{"text": "water the plum"}' localhost:8080/api/notes
curl localhost:8080/api/notes/1      # {"id":1,"text":"water the plum"}
curl localhost:8080/api/notes/x      # 404 {"error":"no route for GET /api/notes/x","status":404}
curl -X PUT localhost:8080/api/notes/1   # 405, Allow: GET, HEAD, OPTIONS
```

## Patterns

| Part | Matches | `req.params` |
|---|---|---|
| `users` | exactly `users` | |
| `:id` | any one part (percent-decoded) | `id` |
| `:id<int>` | a whole number (`-3`, `42`); also `alpha`, `alnum`, `slug` (`a-z 0-9 - _`), `uuid`, `hex` | `id` |
| `:page?` | an optional part, only at the end | `page`, if given |
| `*path`, `*` | the rest of the path, maybe empty; only last | `path`, `*` |

Routes are tried in the order they were added; the first that matches the
path and the method answers. A trailing `/` is ignored unless
`Router(strict_slash: good)`. A bad pattern (`/a/*/b`, `/:id<number>`, a
parameter name used twice) is a `ValueError` when the route is added.

## API

### Router

| Call | |
|---|---|
| `Router(strict_slash = bad, log_errors = good, not_found = default_not_found, on_error = default_on_error)` | a router |
| `r.get(pattern, handler)`, `post`, `put`, `patch`, `delete`, `options`, `any` | add a route; `handler` is `(Request) -> Response`; `get` answers `HEAD` too |
| `r.route(method, pattern, handler)` | a route for any method name |
| `r.use(middleware)` | `(req, next) => ...` around every route of this router and its groups (and, on the top router, around `404`/`405`/`OPTIONS` answers) |
| `r.group(prefix, setup) -> Router` | routes under `prefix` (which may have parameters) with middleware of their own; `setup` adds them, or add them to the returned group |
| `r.handle(req) -> Response` | answer one request, without a network: for tests |
| `r.middleware()` | put the router in an `http.server()` (`app.use(r.middleware())`); unmatched requests go on to the server |
| `r.server() -> http.Server`, `r.start(port, host) -> int`, `r.listen(port, host)` | serve it |
| `r.routes() -> list[str]` | every route as `METHOD /pattern` |

Without a matching route: a path that some route has, with another method,
gets `405` and an `Allow` header (or, for `OPTIONS`, `204` with `Allow`);
anything else goes to `not_found`, a JSON `404` by default.

### Errors

Throw `router.HttpError(message, status)` anywhere in a handler or
middleware to answer with that status. Every error a handler throws goes
to `on_error(req, Failure)`; a `Failure` has `status` (the `HttpError`'s,
else 500), `message` and `error_type`. The default answers
`{"error": message, "status": status}`, hiding the message of anything
that isn't an `HttpError` (`"internal server error"`), and errors other
than `HttpError` are printed to standard error unless `log_errors: bad`.
`router.status_of(e)` gives an error's status.

### Helpers

| Call | |
|---|---|
| `router.param_int(req, name) -> int` | a route parameter as an int, else `HttpError` 400 |
| `router.query_int(req, name, fallback) -> int` | a query parameter as an int, `fallback` if missing, else `HttpError` 400 |
| `router.json_body(req) -> Json` | the body as JSON; `HttpError` 415 for another content type, 400 for an empty or invalid body |
| `router.require_fields(body, fields)` | `HttpError` 400 naming missing fields |
| `router.created(value, location = "")` | `201` with JSON (and `Location`) |
| `router.no_content()` | `204` |
| `router.error_response(status, message)` | the JSON error answer |
| `router.chain(middleware, handler)` | a handler with middleware of its own: `r.get("/admin", router.chain([auth], handler))` |

## Limitations

- Routes are tried in order, one by one: fine for hundreds of routes, not
  for tens of thousands.
- The `not_found` and `on_error` of groups are not used; only the top
  router's are.
- Optional parameters only at the end of a pattern.

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
