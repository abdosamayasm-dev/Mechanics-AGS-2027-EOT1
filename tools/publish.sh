#!/usr/bin/env bash
# Publish docs/ (the book) to the gh-pages branch, which GitHub Pages serves at
#   https://abdosamayasm-dev.github.io/mechanics-ags-2027-eot1/
# Run from the repository root after committing changes on main:  bash tools/publish.sh
set -euo pipefail
W=$(mktemp -d)
git worktree add -q "$W" gh-pages 2>/dev/null || git worktree add -q -B gh-pages "$W" origin/gh-pages
find "$W" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -r docs/. "$W"/ && touch "$W/.nojekyll"
cd "$W" && git add -A && (git commit -q -m "Publish the book ($(git -C - rev-parse --short HEAD 2>/dev/null || date +%F))" || echo "nothing new to publish")
git push -q origin gh-pages && echo "published: https://abdosamayasm-dev.github.io/mechanics-ags-2027-eot1/"
cd - >/dev/null && git worktree remove --force "$W"
