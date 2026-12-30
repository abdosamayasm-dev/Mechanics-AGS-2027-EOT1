#!/usr/bin/env bash
# Runs the whole automated suite against a built place, three tests at a time.
#   tests/run.sh <place.rbxl> [log folder]         (needs `lune` on the PATH)
cd "$(dirname "$0")/.." || exit 1
place=${1:?which place file?}; logs=${2:-$(mktemp -d)}; mkdir -p "$logs"
tests=("data" "loop" "exploit" "save" "odds" "arena_moves" "arena_match" "capture rules" "capture rifles"
	"world abilities" "world places" "world events" "world giants" "multi 1" "multi 2" "multi 3"
	"economy 5 16 1" "economy 5 25 3" "economy 5 10 2")
for i in 1 2 3 4 5 6 7 8 9; do tests+=("walk $i"); done
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do tests+=("buttons $i 12"); done
printf '%s\n' "${tests[@]}" | xargs -P 3 -d '\n' -I{} bash -c 'set -- {}; name=$1; shift; log="'"$logs"'/$(echo "$name $*" | tr -s " " _ | sed "s/_$//").txt"; timeout 170 lune run tests/$name.luau "'"$place"'" "$@" > "$log" 2>&1; grep -hE "^(PASS|FAIL) " "$log" | tail -1 || echo "FAIL $name $* did not finish"'
