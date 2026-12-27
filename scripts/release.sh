#!/bin/sh
# Makes a release commit and tag, after every test passes. It doesn't push: that's up to you.
#
# Usage: sh scripts/release.sh 1.2.3
set -eu

cd "$(dirname "$0")/.."
version="${1:-}"
if ! printf '%s\n' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "Say which version: sh scripts/release.sh 1.2.3" >&2
    exit 2
fi
if [ -n "$(git status --porcelain)" ]; then
    echo "Commit or put away your changes first." >&2
    exit 1
fi
if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
    echo "v$version is already there." >&2
    exit 1
fi

sh scripts/test.sh
sed -i.bak "s/^    version: \".*\"/    version: \"$version\"/" src/package.blood
rm src/package.blood.bak
git commit -q -m "chore: release v$version" src/package.blood
git tag -a "v$version" -m "v$version"
echo "Made v$version. Publish it with: git push --follow-tags && gh release create v$version --generate-notes"
