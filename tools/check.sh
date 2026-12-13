#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# Check the packages, the way CI does: for each one (a top-level directory
# with a plum.toml), or only those named,
#   - plum.toml names the directory and this repository, and has a version;
#   - its LICENSE is the repository's, and it has a README.md;
#   - `plum check` on its entry (and lib), `plum fmt --check` on every
#     .plum file, `plum test`, and `plum package`, as Orchard will run it;
# and README.md's table lists every package, and only those.
#
# Usage: sh tools/check.sh [NAME...]     (PLUM=/path/to/plum to pick one)
set -u
PLUM=${PLUM:-plum}
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root" || exit 1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0
fail() {
    echo "FAIL $1: $2"
    failed=1
}

# toml_key FILE KEY: the string KEY of the [package] table.
toml_key() {
    awk -v key="$2" '
        /^[ \t]*\[/ { inside = ($0 ~ /^[ \t]*\[package\][ \t]*$/) }
        inside && $0 ~ "^[ \t]*" key "[ \t]*=[ \t]*\"" {
            sub("^[ \t]*" key "[ \t]*=[ \t]*\"", ""); sub("\".*$", ""); print; exit
        }' "$1"
}

all=$(for d in */; do d=${d%/}; [ -f "$d/plum.toml" ] && echo "$d"; done)
[ -n "$all" ] || { echo "no packages"; exit 1; }

# README.md's table: a row "| [NAME](NAME/) | ..." for each package.
listed=$(sed -n 's/^| \[\([a-z0-9-]*\)\](\1\/) |.*/\1/p' README.md | sort)
[ "$listed" = "$(echo "$all" | sort)" ] ||
    fail README.md "the table of packages lists: $(echo "$listed" | tr '\n' ' '); the packages are: $(echo "$all" | tr '\n' ' ')"

names=${*:-$all}
for name in $names; do
    dir=$root/$name
    [ -f "$dir/plum.toml" ] || { fail "$name" "no $name/plum.toml"; continue; }
    [ "$(toml_key "$dir/plum.toml" name)" = "$name" ] || fail "$name" "plum.toml's name isn't \"$name\""
    [ "$(toml_key "$dir/plum.toml" repository)" = "https://github.com/plumlang/packages" ] ||
        fail "$name" "plum.toml's repository isn't https://github.com/plumlang/packages"
    [ -n "$(toml_key "$dir/plum.toml" version)" ] || fail "$name" "plum.toml has no version"
    cmp -s LICENSE "$dir/LICENSE" || fail "$name" "$name/LICENSE isn't a copy of LICENSE"
    [ -f "$dir/README.md" ] || fail "$name" "no $name/README.md"
    for key in entry lib; do
        file=$(toml_key "$dir/plum.toml" "$key")
        [ -n "$file" ] || continue
        (cd "$dir" && "$PLUM" check "$file") || fail "$name" "plum check $file"
    done
    find "$dir" -name '*.plum' | sort >"$tmp/files"
    # shellcheck disable=SC2046 # package paths have no spaces (plum package refuses them)
    "$PLUM" fmt --check $(cat "$tmp/files") || fail "$name" "plum fmt --check (run plum fmt)"
    (cd "$dir" && "$PLUM" test) || fail "$name" "plum test"
    mkdir -p "$tmp/$name"
    (cd "$dir" && "$PLUM" package --out "$tmp/$name") || fail "$name" "plum package"
done

if [ "$failed" -ne 0 ]; then
    echo "check: some packages failed (above)"
    exit 1
fi
echo "check: $(echo "$names" | wc -w) package(s) passed with $("$PLUM" version)"
