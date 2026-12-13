# snapshot

Snapshot testing for `plum test`. The first run stores what a test
produced in `__snapshots__/NAME.snap`; every later run compares with it
and fails with a line diff when the output changed:

```text
snapshot "greeting" doesn't match __snapshots__/greeting.snap
diff (- snapshot, + actual):
  Hello,
- world!
+ plum!
if the change is intended, run again with UPDATE_SNAPSHOTS=1 to update the snapshot
```

## Install

```sh
plum add snapshot
```

## Example

```plum
# report_test.plum
seed snapshot

branch render(names: list[str]) -> str {
    plant out = "Team\n"
    for name in names {
        out += "- {name}\n"
    }
    return out
}

branch test_report() {
    snapshot.check("team-report", render(["Ada", "Grace"]))
}

branch test_api_shape() {
    snapshot.check_json("user", {"id": 7, "name": "Ada", "roles": ["admin"]})
}
```

```sh
plum test                       # first run: writes the snapshots, passes
plum test                       # compares with them
UPDATE_SNAPSHOTS=1 plum test    # accept intended changes
```

Commit the `__snapshots__` folder with your tests and review its diffs
like code.

## API

| Call | |
|---|---|
| `snapshot.check(name, text) -> str` | compare `text` with `__snapshots__/NAME.snap`; gives `"new"`, `"same"` or `"updated"`, or fails the test |
| `snapshot.check_json(name, value) -> str` | the same for any data value, stored as JSON indented by two spaces |
| `snapshot.check_lines(name, items) -> str` | the same for a `list[str]`, one item per line |
| `snapshot.Snapshots(dir = "__snapshots__", update = ..., ci = ...)` | a folder of snapshots with its own settings; has `check`, `check_json`, `check_lines`, `read(name) -> str?`, `write(name, text)` and `path_of(name)` |
| `snapshot.is_valid_name(name) -> bool` | letters, digits, `-`, `_` and `.`, not starting with `.`, at most 100 characters; other names are a `ValueError` |
| `snapshot.env_flag(name) -> bool` | is the environment variable set to something other than `""`, `0`, `false` or `no`? |
| `snapshot.DEFAULT_DIR` | `"__snapshots__"` |

What `check` does:

| The snapshot | | |
|---|---|---|
| is missing | writes it and passes | with `CI` set (and no `UPDATE_SNAPSHOTS`): fails, so a forgotten snapshot isn't silently made in CI |
| is the same | passes | |
| differs | fails with a line diff; the file is left alone | with `UPDATE_SNAPSHOTS` set: rewrites it and passes |

`update` and `ci` default to the `UPDATE_SNAPSHOTS` and `CI` environment
variables; set them on a `Snapshots` to decide in code. Line endings are
compared as `\n`, so a checkout that turned them into `\r\n` still
passes.

## Limitations

- The folder is relative to the working directory, so run `plum test`
  from the package's top (where `plum.toml` is), or give a `Snapshots`
  its own `dir`.
- Snapshots are named by hand: Plumlang doesn't tell a test its own name,
  so two tests that use the same name share one snapshot.
- Snapshots no test checks any more are not found or removed; delete them
  by hand.
- Text only: store binary output as hex or Base64 (the `hex` and `base64`
  modules).

## License

Apache-2.0; see [LICENSE](LICENSE). Part of [plumlang/packages](https://github.com/plumlang/packages).
