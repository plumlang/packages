#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# Release a package: tag it NAME-vVERSION (VERSION from NAME/plum.toml),
# push the tag, and open its publish request on Orchard (plumlang/registry)
# with the package's directory. Orchard's workflow then checks out the tag,
# runs `plum package` in NAME/, publishes the bundle and replies on the
# request.
#
# Usage: sh tools/release.sh NAME            tag, push, open the request (gh)
#        sh tools/release.sh --link NAME     tag and push; print the request's link
#
# It refuses when the working tree isn't clean, when HEAD isn't the
# remote's main, when the tag exists, or when the package's checks
# (tools/check.sh NAME) fail. The request is opened as the gh user, who
# must be an owner of the package on Orchard (the first to publish it
# becomes its owner).
set -eu
REGISTRY=plumlang/registry
REPOSITORY=https://github.com/plumlang/packages
REMOTE=${REMOTE:-origin}

link_only=0
if [ "${1:-}" = "--link" ]; then
    link_only=1
    shift
fi
[ $# -eq 1 ] || { echo "usage: sh tools/release.sh [--link] NAME" >&2; exit 2; }
name=$1
die() {
    echo "release: $*" >&2
    exit 1
}

root=$(git rev-parse --show-toplevel)
cd "$root"
case $name in
    *[!a-z0-9-]* | "" | -* | *-) die "'$name' isn't a package name" ;;
esac
[ -f "$name/plum.toml" ] || die "there is no package $name (no $name/plum.toml)"
version=$(awk '
    /^[ \t]*\[/ { inside = ($0 ~ /^[ \t]*\[package\][ \t]*$/) }
    inside && /^[ \t]*version[ \t]*=[ \t]*"/ { sub(/^[^"]*"/, ""); sub(/".*$/, ""); print; exit }' "$name/plum.toml")
echo "$version" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' ||
    die "$name/plum.toml's version '$version' isn't MAJOR.MINOR.PATCH"
tag="$name-v$version"

[ -z "$(git status --porcelain)" ] || die "the working tree isn't clean: commit or stash first"
git fetch --quiet "$REMOTE" main --tags
[ "$(git rev-parse HEAD)" = "$(git rev-parse "$REMOTE/main")" ] ||
    die "HEAD isn't $REMOTE/main: release from the reviewed main (git switch main && git pull)"
if git rev-parse -q --verify "refs/tags/$tag" >/dev/null ||
    [ -n "$(git ls-remote --tags "$REMOTE" "refs/tags/$tag")" ]; then
    die "the tag $tag exists: raise the version in $name/plum.toml"
fi

sh tools/check.sh "$name" || die "$name's checks failed"

git tag -a "$tag" -m "$name $version"
git push --quiet "$REMOTE" "refs/tags/$tag"
echo "pushed the tag $tag"

title="Publish $name $version"
body=$(printf '### Package\n\n%s\n\n### Repository\n\n%s\n\n### Tag\n\n%s\n\n### Directory\n\n%s\n\n### Rules\n\n- [X] I may publish this code, it contains no malware and no secrets, and the name isn'"'"'t squatted.\n' \
    "$name" "$REPOSITORY" "$tag" "$name")
if [ "$link_only" -eq 0 ] && command -v gh >/dev/null 2>&1; then
    url=$(gh issue create --repo "$REGISTRY" --title "$title" --label publish --body "$body") ||
        die "gh couldn't open the request; run again with --link"
    echo "opened the publish request: $url"
    echo "Orchard replies there once the workflow has run."
else
    enc() { printf '%s' "$1" | sed 's/%/%25/g; s/ /%20/g; s/\//%2F/g; s/:/%3A/g; s/+/%2B/g'; }
    echo "Open this link, signed in to GitHub as an owner of $name, and submit the request:"
    echo "  https://github.com/$REGISTRY/issues/new?template=publish.yml&title=$(enc "$title")&package=$(enc "$name")&repository=$(enc "$REPOSITORY")&tag=$(enc "$tag")&directory=$(enc "$name")"
fi
