#!/bin/sh
# guard_repo.sh -- the fence of the repository tree (the rollback of 18.12).
#
# The repository is text, numbers and code only: no 1994 game data, no
# extracted assets, no ScummVM source, no media working data, no builds, no
# saves, no screenshots. See docs/port/notes/W42.95-THE-RULES-OF-THE-REPO.md.
#
# Usage:
#   sh tools/guard_repo.sh [<rev>]     check the tree and the history of <rev> (default HEAD)
#   sh tools/guard_repo.sh --staged    check the staged files (the pre-commit hook)
#
# Exit 0: clean. Exit 1: the tree carries the junk (the list is printed).

set -u

FORBIDDEN_ROOTS='^(game|extracted|source|lore|decomp|saves?|run|export|artifact|AssetsImproved|ail-json|finale|listen|movies?|json|wsa|media|media-work|build[0-9]*|build-.*|builds|dist-win|lolport|scummvm-[^/]*)(/|$)'
FORBIDDEN_FILES='^(ail-opcodes\.json|decomp-inventory\.json|census\.log|census-journal\.txt|fade_[0-9_]+\.ppm)$'
FORBIDDEN_EXT='\.(wsa|shp|cps|pak|tim|emc|voc|adl|xmi|c55|tlk|sav|wav|ogg|mp3|mp4|avi|mkv|png|jpg|jpeg|gif|ppm|iso|7z|rar|tar|gz|tgz|bz2|xz|log)$'
ALLOWED_ZIP='^port/src/gui/themes/[a-z]+\.zip$'
MAX_FILES=4000
MAX_FILE=16777216
MAX_BLOB=33554432

MODE=rev
REV=HEAD
case "${1:-}" in
  --staged) MODE=staged ;;
  -h|--help) echo "usage: sh tools/guard_repo.sh [--staged] [<rev>]"; exit 0 ;;
  "") ;;
  *) REV="$1" ;;
esac

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "guard: not a git repository"; exit 1; }
cd "$ROOT" || exit 1

bad=0
msg() { echo "guard: $*"; }

if [ "$MODE" = staged ]; then
  names=$(git diff --cached --name-only --diff-filter=ACMR)
  files=$(git ls-files | wc -l)
  largest=0
  largest_name=""
  for f in $names; do
    size=$(git cat-file -s ":$f" 2>/dev/null || echo 0)
    [ "$size" -gt "$largest" ] && { largest=$size; largest_name="$f"; }
    if [ "$size" -gt "$MAX_FILE" ]; then
      msg "STAGED FILE TOO LARGE: $f $size bytes (limit $MAX_FILE)"
      bad=1
    fi
  done
  list="$names"
  label=staged
else
  files=$(git ls-tree -r --name-only "$REV" | wc -l)
  list=$(git ls-tree -r --name-only "$REV")
  big=$(git ls-tree -r -l "$REV" | awk -v lim="$MAX_FILE" '{ if ($4 > lim) print $4 " " $5 }')
  if [ -n "$big" ]; then
    msg "FILES TOO LARGE IN $REV (limit $MAX_FILE bytes):"
    echo "$big" | sed 's/^/guard:   /'
    bad=1
  fi
  label="$REV"
fi

bad_paths=$(echo "$list" | grep -E "$FORBIDDEN_ROOTS" || true)
if [ -n "$bad_paths" ]; then
  msg "FORBIDDEN PATHS IN $label (the game data / the old lineage / the builds / the media data):"
  echo "$bad_paths" | head -20 | sed 's/^/guard:   /'
  msg "  ... total: $(echo "$bad_paths" | wc -l)"
  bad=1
fi

bad_names=$(echo "$list" | grep -E "$FORBIDDEN_FILES" || true)
if [ -n "$bad_names" ]; then
  msg "FORBIDDEN ROOT FILES IN $label:"
  echo "$bad_names" | head -20 | sed 's/^/guard:   /'
  bad=1
fi

bad_ext=$(echo "$list" | grep -E "$FORBIDDEN_EXT" | grep -vE "$ALLOWED_ZIP" || true)
if [ -n "$bad_ext" ]; then
  msg "FORBIDDEN EXTENSIONS IN $label (assets, media, archives, logs):"
  echo "$bad_ext" | head -20 | sed 's/^/guard:   /'
  msg "  ... total: $(echo "$bad_ext" | wc -l)"
  bad=1
fi

bad_zip=$(echo "$list" | grep -E '\.zip$' | grep -vE "$ALLOWED_ZIP" || true)
if [ -n "$bad_zip" ]; then
  msg "FORBIDDEN ARCHIVES IN $label:"
  echo "$bad_zip" | head -20 | sed 's/^/guard:   /'
  bad=1
fi

if [ "$files" -gt "$MAX_FILES" ]; then
  msg "TOO MANY FILES IN $label: $files (limit $MAX_FILES) -- the tree is not the product tree"
  bad=1
fi

if [ "$MODE" = rev ]; then
  big_blobs=$(git rev-list --objects "$REV" | git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' 2>/dev/null | awk -v lim="$MAX_BLOB" '$1 == "blob" && $2 > lim { print $2 " " $3 }' | head -10)
  if [ -n "$big_blobs" ]; then
    msg "BIG BLOBS IN THE HISTORY OF $REV (limit $MAX_BLOB bytes):"
    echo "$big_blobs" | sed 's/^/guard:   /'
    bad=1
  fi
fi

# The identity fence: never author or co-author a commit with a shared or
# stranger's email. hermes@nousresearch.com is linked by GitHub to a stranger
# account (Rafa-Ross) and pulls it into the contributors list (W42.95).
if [ "$MODE" = staged ]; then
  for e in "${GIT_AUTHOR_EMAIL:-}" "${GIT_COMMITTER_EMAIL:-}"; do
    case "$e" in
      *nousresearch.com*) msg "FORBIDDEN IDENTITY: $e (the contributors fence, W42.95)"; bad=1 ;;
    esac
  done
else
  bad_id=$(git log --format='%an%n%ae%n%cn%n%ce%n%B' "$REV" 2>/dev/null | grep -i 'nousresearch' | head -5 || true)
  if [ -n "$bad_id" ]; then
    msg "FORBIDDEN IDENTITY IN THE HISTORY OF $REV (a shared Hermes email of a stranger account):"
    echo "$bad_id" | sed 's/^/guard:   /'
    bad=1
  fi
fi

if [ "$bad" -ne 0 ]; then
  msg "REFUSED: the tree of $label violates the repository fence (W42.95)."
  msg "Do NOT push, do NOT filter, do NOT clean by yourself: stop and report to the operator."
  exit 1
fi

msg "OK $label: files=$files (limit $MAX_FILES), no forbidden paths, no file over $MAX_FILE bytes"
exit 0
