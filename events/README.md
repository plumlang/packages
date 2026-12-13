# events

An event emitter for Plumlang: parts of a program subscribe to events by
name, and are called in order each time one is emitted.

## Install

```sh
plum add events
```

## Example

```plum
seed events

plant bus = events.Emitter()

bus.on("user.joined", (user) => {
    drop("welcome, {user.get("name").str() ?? "?"}")
})
plant audit = bus.on_any((event, payload) => drop("[audit] {event}"))
bus.once("ready", (p) => drop("ready (only once)"))

bus.emit("ready")
bus.emit("ready")                             # only [audit]: the once listener is gone
bus.emit("user.joined", {"name": "Ada", "id": 1})

bus.off(audit)
drop(bus.emit("user.joined", {"name": "Alan"}))   # welcome, Alan, then 1 (listeners called)

# keep going when a listener fails, and collect the errors
bus.on("save", (p) => {
    throw IOError("disk full")
})
bus.on("save", (p) => drop("saved to backup"))
for e in bus.emit_all("save") {
    drop("a listener failed: {e.message}")
}
```

## API

### Emitter

`events.Emitter(max_listeners: int = 100)`

| Method | What it does |
|---|---|
| `on(event: str, handler: (Json) -> none) -> int` | call `handler` with the payload on every `emit(event)`; gives an id for `off` |
| `once(event: str, handler: (Json) -> none) -> int` | the same, for the next emit only |
| `on_any(handler: (str, Json) -> none) -> int` | call `handler` with the name and payload of every event, after that event's own listeners |
| `off(id: int) -> bool` | remove a listener; `bad` if it was already gone |
| `off_event(event: str) -> int` | remove every listener of `event`; gives how many |
| `clear()` | remove every listener |
| `emit(event: str, payload: Json = none) -> int` | call the listeners; gives how many were called |
| `emit_all(event: str, payload: Json = none) -> list[Error]` | call every listener even if some throw; gives their errors |
| `listener_count(event) -> int`, `has_listeners(event) -> bool` | the listeners of `event` (not counting `on_any`) |
| `event_names() -> list[str]` | the events that have listeners, in the order they got their first |
| `listeners(event) -> list[Listener]` | the listeners of `event`, in calling order |

A `Listener` has `id`, `event` ("" for `on_any`) and `once`, and
`call(event, payload)` to run its handler directly.

### How emit behaves

- Listeners are called in the order they were added, then the `on_any`
  listeners.
- A `once` listener is removed before it is called, so an `emit` of the
  same event from inside it doesn't call it again.
- A listener added during an `emit` is first called by the next one; a
  listener removed during an `emit`, before its turn, is not called.
- An error thrown by a listener comes out of `emit`, and the listeners
  after it are not called. `emit_all` calls them all and gives back the
  errors.
- When one event gets more than `max_listeners` listeners, a warning goes
  to standard error once (0 turns it off): usually a listener added in a
  loop and never removed.

## Design: why payloads are Json

Plumlang 2.3 has no generic trees, so an emitter can't be declared as
"carrying `Order` payloads". The choices were a payload type that holds
anything (`Json`: numbers, strings, bools, `none`, lists, maps, and tree
objects, which `Json` keeps as their fields) or no payload at all. `Json`
is what `json`, `toml` and `net.http` already use for plain data, and its
methods (`get`, `int`, `str`, ...) never throw, so a listener can read a
payload in one line with a `??` default.

When you want the compiler to check payloads, a typed bus over a `kind` of
your own takes a dozen lines, and an exhaustive `match` makes sure every
event is handled:

```plum
kind AppEvent {
    UserJoined(name: str)
    Message(sender: str, text: str)
}

tree Bus {
    _handlers: list[(AppEvent) -> none] = []

    branch on(handler: (AppEvent) -> none) {
        self._handlers.push(handler)
    }

    branch emit(event: AppEvent) {
        for h in self._handlers {
            h(event)
        }
    }
}

plant bus = Bus()
bus.on((e) => match e {
    UserJoined(name) => drop("{name} joined")
    Message(sender, text) => drop("{sender}: {text}")
})
bus.emit(AppEvent.Message("Ada", "hello"))
```

## Limitations

- Payloads are `Json`: a tree object passed as a payload arrives as its
  fields, not as the object (see the design note above).
- Synchronous: `emit` calls every listener before it returns. To handle
  an event in the background, `spawn` from inside the listener.
- Tasks share nothing, so an emitter belongs to one task; use a
  `Channel` to send events between tasks.
- No wildcard or namespace patterns (`user.*`); `on_any` sees every
  event and can filter by name.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
