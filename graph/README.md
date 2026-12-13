# graph

Directed and undirected graphs for Plumlang, with `str` node names and
`float` edge weights, and the classic algorithms: breadth- and
depth-first search, shortest paths by edge count and by weight
(Dijkstra), topological sort, cycle detection, connected and strongly
connected components, and Graphviz DOT output. Nodes and neighbours keep
the order they were added in, so every result is deterministic.

## Install

```sh
plum add graph
```

## Example

```plum
seed graph

plant roads = graph.Graph()
roads.add_edge("Amsterdam", "Utrecht", 45)
roads.add_edge("Utrecht", "Arnhem", 65)
roads.add_edge("Amsterdam", "Amersfoort", 52)
roads.add_edge("Amersfoort", "Arnhem", 50)
drop(roads.cheapest_path("Amsterdam", "Arnhem"))  # Amsterdam -> Amersfoort -> Arnhem (102.0)
drop(roads.shortest_path("Amsterdam", "Arnhem"))  # ["Amsterdam", "Utrecht", "Arnhem"]
drop(roads.bfs("Utrecht"))                        # ["Utrecht", "Amsterdam", "Arnhem", "Amersfoort"]

plant build = graph.Graph(directed: good)
build.add_edge("parse", "check")
build.add_edge("check", "compile")
build.add_edge("lex", "parse")
drop(build.topological_sort())                    # ["lex", "parse", "check", "compile"]
build.add_edge("compile", "parse")
drop(build.find_cycle())                          # ["parse", "check", "compile", "parse"]
drop(build.strongly_connected())                  # [["lex"], ["parse", "compile", "check"]]
```

## API

`Graph(directed: bool = bad)` makes an empty graph; `from_edges(pairs:
list[list[str]], directed: bool = bad)` one from `[from, to]` pairs.
Methods that take a node throw a `ValueError` if there is no such node.

| Method | What it does |
|---|---|
| `add_node(node) -> bool` | add a node; good if it is new |
| `add_edge(from, to, weight: float = 1.0)` | add an edge and its nodes; again changes the weight |
| `remove_edge(from, to) -> bool`, `remove_node(node) -> bool` | take out (a node with its edges) |
| `has_node`, `has_edge`, `weight(from, to) -> float?` | look up |
| `nodes()`, `edges() -> list[Edge]` | everything, in the order added (an undirected edge once) |
| `node_count()`, `edge_count()`, `is_directed()` | size and kind |
| `neighbors(node)`, `predecessors(node)` | where its edges go, and come from |
| `out_degree(node)`, `in_degree(node)` | how many |
| `bfs(start)`, `dfs(start) -> list[str]` | the reachable nodes, breadth first or depth first (pre-order) |
| `shortest_path(from, to) -> list[str]?` | fewest edges, ignoring weights |
| `hops(from) -> map[str, int]` | edges on a shortest path to each reachable node |
| `cheapest_path(from, to) -> Path?` | least total weight (Dijkstra); `Path` has `nodes` and `cost` |
| `distances(from) -> map[str, float]` | least total weight to each reachable node |
| `topological_sort() -> list[str]` | directed only; `ValueError` naming a cycle |
| `find_cycle() -> list[str]?`, `has_cycle()` | a cycle like `["a", "b", "a"]` |
| `components() -> list[list[str]]`, `is_connected()` | connected (weakly, if directed) |
| `strongly_connected() -> list[list[str]]` | Kosaraju; for undirected graphs the same as `components` |
| `reversed() -> Graph` | every edge turned around |
| `to_dot(name: str = "G") -> str` | Graphviz DOT |

An `Edge` has `from`, `to` and `weight`.

## Limitations

- Node names are `str` (Plumlang 2.3 has no generic trees); keep other
  data in a `map[str, ...]` keyed by name.
- At most one edge each way between two nodes: no multigraphs. In an
  undirected graph a cycle needs three nodes or a loop; going back along
  the same edge doesn't count.
- Dijkstra needs weights of 0 or more and throws a `ValueError` on a
  negative weight; there is no Bellman-Ford. No minimum spanning trees,
  maximum flow or A* yet.
- All searches are iterative, so deep graphs don't overflow the stack.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
