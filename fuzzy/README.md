# fuzzy

Fuzzy string matching for Plumlang: edit distances, the Jaro and
Jaro-Winkler similarities, and a ranked search for "go to file" boxes and
"did you mean?" messages. Everything counts characters (code points), so
`café` and `cafe` are one edit apart.

## Install

```sh
plum add fuzzy
```

## Example

```plum
seed fuzzy

drop(fuzzy.levenshtein("kitten", "sitting"))            # 3
drop(fuzzy.damerau("ca", "ac"))                         # 1
drop("{fuzzy.jaro_winkler("MARTHA", "MARHTA"):.3}")     # 0.961
for m in fuzzy.search("aple", ["grape", "apple", "pineapple", "banana"]) {
    drop(m)                                             # apple (0.947), then pineapple (0.740)
}
drop(fuzzy.best("bananna", ["apple", "banana"]) ?? "")  # banana
drop(fuzzy.suggest("instal", ["install", "init", "list"]))  # ["install"]
```

## API

| Name | What it does |
|---|---|
| `levenshtein(a, b) -> int` | insertions, deletions and substitutions to turn `a` into `b` |
| `damerau(a, b) -> int` | the same, with swapping two adjacent characters as one edit: the optimal string alignment distance |
| `similarity(a, b) -> float` | `1 - levenshtein / longer length`, 0.0 to 1.0 |
| `jaro(a, b) -> float` | the Jaro similarity, 0.0 to 1.0 |
| `jaro_winkler(a, b, scale: float = 0.1) -> float` | Jaro raised for a common prefix of up to 4 characters; `scale` from 0 to 0.25 |
| `lcs_length(a, b) -> int` | the length of the longest common subsequence |
| `subsequence(pattern, text) -> bool` | are `pattern`'s characters in `text`, in order? |
| `score(query, candidate, ignore_case: bool = good) -> float` | how `search` rates one candidate |
| `search(query, candidates, threshold: float = 0.7, limit: int = 0, ignore_case: bool = good) -> list[Match]` | the candidates scoring at least `threshold`, best first |
| `best(query, candidates, threshold: float = 0.0, ignore_case: bool = good) -> str?` | the best candidate, or `none` |
| `suggest(word, candidates, max_distance: int = 2) -> list[str]` | candidates within `max_distance` edits, nearest first |
| `Match` | `text`, `index` (in the candidates) and `score`; prints as `text (0.947)` |

`score` is the Jaro-Winkler similarity, lifted to at least 0.9 when the
candidate starts with the query, 0.8 when it contains it, and 0.7 when
it has the query's characters in order, each plus a little for how much
of the candidate the query covers. An exact match is 1.0.

Reference values the tests check: `jaro_winkler` gives 0.961 for
MARTHA/MARHTA, 0.840 for DWAYNE/DUANE and 0.813 for DIXON/DICKSONX;
`levenshtein("kitten", "sitting")` is 3.

## Limitations

- `damerau` is the optimal string alignment distance, not the
  unrestricted Damerau-Levenshtein distance: a substring is never edited
  twice, so `damerau("CA", "ABC")` is 3 (the unrestricted distance is 2).
- `ignore_case` folds only ASCII letters, as `str.lower()` does.
- The distances take time proportional to the product of the lengths;
  they are meant for words, names and paths, not whole documents.
- No Unicode normalization: `é` written as one code point and as `e`
  plus a combining accent are different.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
