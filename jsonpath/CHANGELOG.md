# Changelog

## Unreleased

- Docs: the module's example seeds `fs`, which it uses, so it compiles
  (#17).

## 1.0.1

- Comparisons in filters (`<`, `<=`, `>`, `>=`) compare whole numbers
  that fit an int exactly on Plumlang 2.4 too: from 2.4, `type_of` on a
  `Json` value gives "Json", so `$[?@ > 9007199254740992]` compared as
  floats and missed `9007199254740993`. A whole float such as `3.0` is
  now compared exactly with an int as well.

## 1.0.0

- First release: RFC 9535 JSONPath with `query`, `nodes`, `paths`,
  `first`, `compile`, `problem`, `is_valid` and `normalized_path`;
  filters with comparisons, `&&`, `||`, `!`, and the functions
  `length`, `count` and `value`.
