# Changelog

## 1.0.1

- `render` and `stringify_yaml` work the same on Plumlang 2.3 and 2.4.
  From 2.4, `type_of` on a `Json` value gives "Json", so every string
  was written in quotes (`title: "Hello"`); the YAML writer now asks
  the value for its kind (`type_name`). The output is as 1.0.0's on
  2.3.

## 1.0.0

- First release: `parse`, `strip`, `detect`, `has_front_matter`,
  `render`, `parse_yaml` and `stringify_yaml`, with YAML (a documented
  subset), TOML and JSON front matter.
