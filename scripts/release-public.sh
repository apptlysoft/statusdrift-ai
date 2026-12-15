#!/usr/bin/env bash
# Copy the committed files of this development repo into the public repo
# (github.com/apptlysoft/statusdrift-ai) and commit them there.
#
# The public checkout lives next to this one, in ../statusdrift-ai-public, and
# has its own local git identity (apptlysoft). History is not copied: each
# release is one commit on the public side. Nothing is pushed; review the
# commit and run `git push` in the public checkout with apptlysoft credentials.
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
public="${PUBLIC_DIR:-$here/../statusdrift-ai-public}"

cd "$here"
if [ -n "$(git status --porcelain)" ]; then
  echo "Uncommitted changes here; commit them first." >&2
  exit 1
fi
if [ ! -d "$public/.git" ]; then
  echo "No public checkout at $public" >&2
  exit 1
fi
if [ "$(git -C "$public" config --local user.name || true)" != "apptlysoft" ]; then
  echo "Public checkout has no local apptlysoft identity; refusing to commit." >&2
  exit 1
fi

scripts/check.sh

version="$(python3 -c "import json; print(json.load(open('.claude-plugin/plugin.json'))['version'])")"
source_commit="$(git rev-parse --short HEAD)"

# Replace the public tree with exactly what is committed here.
git -C "$public" rm -rq --ignore-unmatch . >/dev/null 2>&1 || true
git archive HEAD | tar -x -C "$public"
git -C "$public" add -A

if git -C "$public" diff --cached --quiet; then
  echo "Public checkout already matches $source_commit."
  exit 0
fi
git -C "$public" commit -q -m "Release $version"
echo "Committed release $version (from $source_commit) in $public"
echo "Next: cd $public && git push -u origin main"
