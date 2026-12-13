# heap

Binary heaps and priority queues for Plumlang: take out the smallest (or
largest, or first by any rule you give) of a changing set of values in
O(log n).

## Install

```sh
plum add heap
```

## Example

```plum
seed heap

plant h = heap.from_ints([5, 1, 4, 2, 3])   # heapify, O(n)
h.push(0)
drop(h.peek() ?? -1)                         # 0
drop(h.pop(), h.pop())                       # 0 1
drop(h.sorted())                             # [2, 3, 4, 5], the heap is unchanged

plant top = heap.ints(max: good)             # a max-heap
top.push_all([3, 9, 4])
drop(top.pop())                              # 9

# any order: shortest word first
plant words = heap.strs_by(["plum", "fig", "apricot"], (a, b) => len(a) < len(b))
drop(words.drain())                          # ["fig", "plum", "apricot"]

drop(heap.largest_ints([7, 2, 9, 4], 2))     # [9, 7]

# a priority queue of any plain data; equal priorities come out in order
plant jobs = heap.PriorityQueue()
jobs.push({"name": "backup", "disk": "/dev/sda"}, 5.0)
jobs.push("send email", 1.0)
jobs.push("send sms", 1.0)
while not jobs.is_empty() {
    plant job = jobs.pop()
    drop(job.priority, job.value)
}
# 1.0 send email
# 1.0 send sms
# 5.0 {"name": "backup", "disk": "/dev/sda"}
```

## API

Plumlang 2.3 has no generic trees, so there is one heap tree per item
type, all with the same methods: `Heap` (int), `FloatHeap` (float) and
`StrHeap` (str). For other values, use `PriorityQueue`, or keep your
objects in a list and push their indexes onto a `Heap` with a `before`
that compares the objects.

### Making a heap

| Name | What it does |
|---|---|
| `ints(max: bool = bad) -> Heap` | an empty min-heap, or max-heap when `max` |
| `from_ints(values: list[int], max: bool = bad) -> Heap` | a heap of `values`, built in O(n) |
| `ints_by(values: list[int], before: (int, int) -> bool) -> Heap` | a heap ordered by `before` |
| `Heap()`, `Heap(before)` | the tree itself: a min-heap, or ordered by `before` |
| `floats`, `from_floats`, `floats_by`, `FloatHeap` | the same for `float` |
| `strs`, `from_strs`, `strs_by`, `StrHeap` | the same for `str` (byte order) |

`before(a, b)` is good when `a` should come out before `b`. It must be a
strict order (never good for `before(a, a)`), or the heap gives values in
no reliable order.

### Methods (`Heap`, `FloatHeap`, `StrHeap`)

| Method | What it does |
|---|---|
| `push(value)` | add a value, O(log n) |
| `push_all(values)` | add several; rebuilds in O(n) when they outnumber the heap |
| `peek() -> T?` | the next value without taking it, `none` when empty |
| `pop() -> T` | take out the next value, O(log n); `IndexError` when empty |
| `try_pop() -> T?` | the same, but `none` when empty |
| `push_pop(value) -> T` | push then pop, in one step |
| `replace(value) -> T` | pop then push, in one step; `IndexError` when empty |
| `len() -> int`, `is_empty() -> bool`, `clear()` | size, and emptying |
| `sorted() -> list[T]` | every value in pop order, leaving the heap as it is |
| `drain() -> list[T]` | pop every value, in order |
| `to_list() -> list[T]` | a copy of the values in internal (heap) order |
| `is_valid() -> bool` | does the heap property hold? (for tests) |

### Choosing a few

| Name | What it does |
|---|---|
| `smallest_ints(values, n)`, `largest_ints(values, n)` | the `n` smallest (smallest first) or largest (largest first), O(len · log n) |
| `smallest_floats`, `largest_floats`, `smallest_strs`, `largest_strs` | the same for floats and strings |

### PriorityQueue

`PriorityQueue(max: bool = bad)` holds `Json` values (numbers, strings,
bools, `none`, lists, maps, or tree objects, which `Json` keeps as their
fields) with a `float` priority. The lowest priority comes out first, the
highest when `max` is good, and equal priorities come out first in, first
out.

| Method | What it does |
|---|---|
| `push(value: Json, priority: float)` | add an item; `ValueError` for a NAN priority |
| `peek() -> Entry?`, `pop() -> Entry`, `try_pop() -> Entry?` | as for heaps |
| `len()`, `is_empty()`, `clear()`, `drain() -> list[Entry]` | as for heaps |

An `Entry` has `value: Json`, `priority: float` and `seq: int` (the
order it was pushed in, which breaks ties).

## Limitations

- No generic heap: the item types are `int`, `float`, `str`, and `Json`
  in `PriorityQueue`. A `Json` value can't give back the tree object that
  was pushed, only its fields.
- No decrease-key or removal of an arbitrary item. For Dijkstra-style
  updates push the item again with its new priority and skip stale
  entries when they come out.
- A `FloatHeap` holding NAN orders nothing reliably (NAN compares false
  both ways); `PriorityQueue` refuses NAN priorities.
- Not safe to share between tasks (no locking); tasks share nothing
  anyway, so give each task its own heap.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
