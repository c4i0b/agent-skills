#!/usr/bin/env bash
# Inventory coverage: every skill appears in BOTH inventories (the README
# layout block and the AGENTS.md structure list); every category also
# appears in llms.txt. Red: reading-list drift at inventory level is a
# named anti-pattern in AGENTS.md with nothing checking it — a new skill
# can silently miss an inventory, a stale entry can outlive a rename.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

# leaf name (the directory holding a SKILL.md) must appear in both
# inventories: as "<leaf>/" in the README layout, as a word in the
# AGENTS.md structure list.
while IFS= read -r dir; do
  leaf="$(basename "$dir")"
  grep -q -- "$leaf/" "$root/README.md" \
    || { echo "FAIL: $leaf/ missing from README layout"; fail=1; }
  grep -qw -- "$leaf" "$root/AGENTS.md" \
    || { echo "FAIL: $leaf missing from AGENTS.md structure"; fail=1; }
done < <(find "$root/skills" -name SKILL.md -printf '%h\n' | sort)

# every category must appear in all three indexes
while IFS= read -r cat; do
  name="$(basename "$cat")"
  for f in README.md AGENTS.md llms.txt; do
    grep -q -- "$name" "$root/$f" \
      || { echo "FAIL: $name missing from $f"; fail=1; }
  done
done < <(find "$root/skills" -mindepth 1 -maxdepth 1 -type d | sort)

[ "$fail" -eq 0 ] && echo "inventory check: ALL SKILLS COVERED"
exit "$fail"
