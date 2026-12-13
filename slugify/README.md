# slugify

Text to URL slugs, for Plumlang: lowercase ASCII letters and digits, each
run of anything else made one `-`, none at either end. Accented Latin
letters are folded to plain ones (`é` to `e`, `ß` to `ss`), apostrophes
are dropped (`don't` to `dont`) and `&` is `and`.

```sh
plum add slugify
```

```plum
seed slugify

drop(slugify.slugify("Hello, World!"))            # hello-world
drop(slugify.slugify("Crème Brûlée & Café"))      # creme-brulee-and-cafe
drop(slugify.slugify("Hello World", "_"))         # hello_world
drop(slugify.shorten("a-very-long-title", 10))    # a-very
drop(slugify.is_slug("hello-world"))              # good
```

| Function | What it gives |
|---|---|
| `slugify(text, separator = "-")` | The slug of `text`, its words joined by `separator`. |
| `shorten(slug, max, separator = "-")` | `slug` cut to at most `max` characters, at a separator when it can be, so words stay whole. |
| `is_slug(text, separator = "-")` | Whether `text` is already a slug: not empty, and what `slugify` makes of it. |

Letters of other scripts are left out (`日本 2026` gives `2026`).

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
