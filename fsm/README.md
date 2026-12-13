# fsm

Finite state machines for Plumlang: declare the states and the events
that move between them, with guards and hooks, then fire events. A move
the machine doesn't allow is an error, never silently ignored.

## Install

```sh
plum add fsm
```

## Example

```plum
seed fsm

plant order = fsm.Machine("cart")
order.transition_if("checkout", "cart", "paid", (p) => (p.get("card_ok").bool() ?? bad))
order.transition("checkout", "cart", "declined")      # when the guard above says no
order.transition("ship", "paid", "shipped")
order.transition("deliver", "shipped", "delivered")
order.transition("cancel", "*", "cancelled")          # from any state
order.state("delivered", final: good)

order.on_enter("shipped", (s) => drop("shipping, because of '{s.event}'"))
order.on_transition((s) => drop("  {s}"))

order.fire("checkout", {"card_ok": good})             #   cart --checkout--> paid
order.fire("ship")                                    #   paid --ship--> shipped
                                                      # shipping, because of 'ship'
drop(order.current(), order.events())                 # shipped ["deliver", "cancel"]

try {
    order.fire("checkout")
} catch e: fsm.TransitionError {
    drop(e.message)   # fsm: can't fire 'checkout' in state 'shipped': 'shipped' has no transition for it
}

order.fire("deliver")                                 #   shipped --deliver--> delivered
drop(order.is_final(), order.path())   # good ["cart", "paid", "shipped", "delivered"]
```

## API

### Defining a machine

`fsm.Machine(initial: str)` starts in `initial`. States are known from
the transitions that name them. Each of these gives the machine back, so
calls can be chained.

| Method | What it does |
|---|---|
| `transition(event, from, to)` | `event` moves the machine from `from` to `to`; `from` may be `"*"`, any state |
| `transitions(event, from: list[str], to)` | the same from each of several states |
| `transition_if(event, from, to, guard: (Json) -> bool)` | only when `guard(payload)` is good |
| `state(name, final: bool = bad)` | declare a state, and whether it is final |
| `on_enter(state, hook: (Step) -> none)` | run after entering `state` (`"*"`: every state) |
| `on_exit(state, hook: (Step) -> none)` | run before leaving `state`; if it throws, the machine stays |
| `on_transition(hook: (Step) -> none)` | run on every move, between the exit and enter hooks |

When several transitions fit an event in a state, the first one added
whose guard allows wins, so guarded alternatives followed by an unguarded
fallback read top to bottom.

### Running it

| Method | What it does |
|---|---|
| `fire(event, payload: Json = none) -> str` | make the move and give the new state; `TransitionError` if it isn't allowed |
| `try_fire(event, payload = none) -> bool` | fire if allowed; gives whether it did |
| `can(event, payload = none) -> bool` | is the move allowed now (guards included)? |
| `current() -> str`, `is_in(state) -> bool`, `is_final() -> bool` | where the machine is |
| `events() -> list[str]` | events with a transition from the current state (guards not asked) |
| `states() -> list[str]`, `rules() -> list[Rule]` | what it knows |
| `history() -> list[Step]`, `path() -> list[str]` | the moves made, and the states visited |
| `undo() -> str` | go back one step (no hooks); `ValueError` if there is none |
| `reset()` | back to the initial state, history forgotten (no hooks) |
| `restore(state)` | jump to a known state (no hooks): for loading a saved machine |
| `to_dot(name = "fsm") -> str` | Graphviz DOT, to draw the machine |
| `history_limit: int` | the most steps kept (1000; 0 keeps none) |

A `Step` has `from`, `to`, `event` and `payload`, and prints as
`from --event--> to`. A `TransitionError` (an `Error`) has `state` and
`event`, and its message says whether no transition fit or no guard
allowed it.

A `fire` called from inside a hook is queued and made when the current
move is done (so an `on_enter` can move on by itself); inside the hook it
gives the state as it is then.

## Limitations

- States and events are strings, checked when the machine runs, not by
  the compiler. Keep them in `root` constants to catch typos early.
- Payloads and guards take `Json` (any plain data), since Plumlang 2.3
  has no generic trees.
- No hierarchical (nested) or parallel states, and no timers; `fire` from
  a timer task of your own.
- `undo` and `restore` don't run hooks or guards: they move the machine
  directly.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
