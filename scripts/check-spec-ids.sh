#!/usr/bin/env bash
# Checks the requirement ids in docs/spec/ (see docs/spec/STYLE.md).
# Fails when:
#  - an id is defined twice
#  - an id defined on origin/main is no longer defined and is not retired
#  - an OPEN(HMN-..., #N) marker refers to an undefined id
# Definitions: ids inside <sub>...</sub> tags, and `### HMN-...` headings
# (old area files, while the migration is ongoing).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
spec=docs/spec
base=${SPEC_BASE_REF:-origin/main}

# definitions <file-contents on stdin> -> one id per line
defs() {
  { grep -oE '<sub>[^<]*</sub>' | grep -oE 'HMN-[A-Z]+-[0-9]+' || true
  } 
}
heads() { { grep -oE '^### HMN-[A-Z]+-[0-9]+' | grep -oE 'HMN-[A-Z]+-[0-9]+' || true; }; }

spec_files() { ls "$spec"/*.md | grep -v -e '/STYLE.md$' -e '/COVERAGE.md$'; }

current=$(for f in $(spec_files); do
  [ "$(basename "$f")" = README.md ] && { defs <"$f"; continue; }
  defs <"$f"; heads <"$f"
done | sort)

retired=$(awk '/^## Retired requirements/{r=1;next} /^## /{r=0} r' "$spec/README.md" \
  | grep -oE 'HMN-[A-Z]+-[0-9]+' | sort -u || true)

fail=0
dups=$(printf '%s\n' "$current" | grep . | uniq -d || true)
if [ -n "$dups" ]; then
  echo "ERROR: ids defined more than once:"; echo "$dups" | sed 's/^/  /'; fail=1
fi

if git rev-parse --verify -q "$base" >/dev/null; then
  old=$(for f in $(git ls-tree --name-only "$base" "$spec/" | grep '\.md$' | grep -v -e '/STYLE.md$' -e '/COVERAGE.md$'); do
    git show "$base:$f" | { defs; } ; git show "$base:$f" | heads
  done | sort -u)
  missing=$(comm -23 <(printf '%s\n' "$old" | grep .) <(printf '%s\n' "$current" | sort -u) \
    | comm -23 - <(printf '%s\n' "$retired" | grep . || true) || true)
  if [ -n "$missing" ]; then
    echo "ERROR: ids defined on $base but no longer defined, and not retired:"
    echo "$missing" | sed 's/^/  /'; fail=1
  fi
else
  echo "warning: $base not found, skipping the removed-id check" >&2
fi

refs=$(cat $(spec_files) | grep -oE 'OPEN\(HMN-[A-Z]+-[0-9]+, #[0-9]+\)' | grep -oE 'HMN-[A-Z]+-[0-9]+' | sort -u || true)
undef=$(comm -23 <(printf '%s\n' "$refs" | grep .) <(printf '%s\n' "$current" | sort -u) || true)
if [ -n "$undef" ]; then
  echo "ERROR: OPEN markers refer to undefined ids:"; echo "$undef" | sed 's/^/  /'; fail=1
fi

[ "$fail" -eq 0 ] && echo "spec ids OK"
exit "$fail"
