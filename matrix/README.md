# matrix

Dense matrices of floats for Plumlang, with vectors as plain
`list[float]`: add, subtract and multiply (with `+`, `-` and `*`),
transpose, determinant, inverse, rank, powers, and solving linear systems
by Gaussian elimination with partial pivoting. Sizes that don't fit and
singular matrices throw a `ValueError` that says so.

## Install

```sh
plum add matrix
```

## Example

```plum
seed matrix

plant a = matrix.from_rows([[2, 1, -1], [-3, -1, 2], [-2, 1, 2]])
drop(a.shape(), a.rank())                      # 3x3 3
drop("{a.determinant():.3}")                   # -1.000
plant x = a.solve([8, -11, -3])                # 2x + y - z = 8, ...
drop(matrix.approx_equal(x, [2, 3, -1]))       # good
drop(a.inverse().format(digits: 1))
# [ 4.0,  3.0, -1.0]
# [-2.0, -2.0,  1.0]
# [ 5.0,  4.0, -1.0]

plant b = matrix.from_rows([[1, 2], [3, 4]])
drop(b * b)                                    # [[7.0, 10.0], [15.0, 22.0]]
drop(b.transpose() + matrix.identity(2))       # [[2.0, 3.0], [2.0, 5.0]]
drop(b.apply([1, 1]))                          # [3.0, 7.0]
drop(matrix.dot([1, 2, 3], [4, 5, 6]))         # 32.0
```

## API

Making matrices (rows and columns are at least 1):

| Name | What it does |
|---|---|
| `Matrix(rows, cols, data: list[float] = [])` | zeros, or `data` row by row (`rows * cols` entries) |
| `from_rows(rows: list[list[float]]) -> Matrix` | from equal-length rows; ints are fine |
| `identity(n)`, `filled(rows, cols, value)`, `diagonal(values)` | the usual |
| `column(v)`, `row_vector(v)` | a vector as a one-column or one-row matrix |

`Matrix` methods (`IndexError` for a position outside, `ValueError` for
sizes that don't fit):

| Method | What it does |
|---|---|
| `rows()`, `cols()`, `shape() -> str`, `is_square()` | size |
| `get(i, j)`, `set(i, j, value)` | one entry, from 0 |
| `row(i)`, `col(j) -> list[float]`, `to_rows()` | as vectors |
| `plus`, `minus`, `times`, `negate` | `a + b`, `a - b`, `a * b` (matrix product), `-a` |
| `scale(k)`, `map(f)` | every entry times `k`, or through `f` |
| `apply(v: list[float]) -> list[float]` | the matrix times a column vector |
| `transpose()`, `trace()`, `power(n)` | `power(0)` is the identity |
| `determinant() -> float` | by elimination with partial pivoting |
| `inverse() -> Matrix` | Gauss-Jordan; `ValueError` if singular |
| `solve(b: list[float]) -> list[float]` | `x` with `a.apply(x) == b` |
| `solve_matrix(b: Matrix) -> Matrix` | `X` with `a * X == b` |
| `rank() -> int` | linearly independent rows |
| `is_symmetric(tolerance)`, `approx_equals(other, tolerance)` | with `EPSILON` (1e-9) by default |
| `equals` (`==`) | the same size and exactly the same entries |
| `copy()` | an independent copy |
| `format(digits: int = 2) -> str` | aligned rows, one per line; `str(m)` gives `[[...], [...]]` |

Vector functions on `list[float]`: `dot`, `norm`, `normalize`, `add`,
`sub`, `scale(v, k)`, `cross` (3-vectors) and `approx_equal(a, b,
tolerance)`.

## Limitations

- Floats only (64-bit), so results carry rounding: compare with
  `approx_equals`, not `==`. A matrix counts as singular when a pivot is
  below about 1e-13 times its largest entry times its size.
- Dense storage and textbook algorithms (O(n³) products, elimination):
  fine for hundreds of rows, not for large sparse systems. No
  eigenvalues, decompositions (LU, QR, SVD) or least-squares solving for
  non-square systems.
- A `Matrix` is a tree object, so assigning one shares it; `set` changes
  it in place, and `copy()` gives an independent one. The operations
  (`+`, `transpose`, `inverse`...) always return new matrices.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
