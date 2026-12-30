#!/usr/bin/env bash
# Builds everything a player or developer needs into dist/. Needs `rojo` and `lune` on the PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
base=$(mktemp -u).rbxl
rojo build default.project.json -o "$base"
lune run build/build "$base" dist/SnipeForPowers.rbxl dist/SnipeForPowers.rbxlx
rm -f "$base" dist/SnipeForPowers_Source.zip
zip -qr dist/SnipeForPowers_Source.zip src build tools tests docs default.project.json stylua.toml ./*.md
ls -la dist
