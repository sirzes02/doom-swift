#!/bin/bash
# Copies the numbers of the original tables.c to DoomKit/Sources/DoomKit/Resources, one per line, for Tables.swift to read.
# They are copied and not computed because no formula gives exactly the same values.
#   ./scripts/generate-tables.sh
set -euo pipefail
cd "$(dirname "$0")/.."

readonly SOURCE="reference/DOOM/linuxdoom-1.10/tables.c"
readonly TARGET="DoomKit/Sources/DoomKit/Resources"

[[ -f "$SOURCE" ]] || { echo "❌ $SOURCE not found." >&2; exit 1; }
mkdir -p "$TARGET"

# generate <table> <how many numbers it must have>
generate() {
    local file="$TARGET/$1.txt" count
    # From the line after "int finesine[10240] =" to "};", every number on its own line
    sed -n "/^[a-z_]* $1\[[0-9]*\] *=/,/^};/p" "$SOURCE" | sed 1d | grep -oE -- '-?[0-9]+' > "$file"
    count="$(wc -l < "$file" | tr -d ' ')"
    [[ "$count" == "$2" ]] || { echo "❌ $1 has $count numbers, expected $2." >&2; exit 1; }
    echo "✅ $file ($count numbers)"
}

generate finesine 10240
generate finetangent 4096
generate tantoangle 2049
