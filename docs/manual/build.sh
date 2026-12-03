#!/usr/bin/env bash
# Build the COD3S Data user manual (PDF) from the repository's Markdown docs.
#
#   docs/manual/build.sh                 # -> docs/manual/cod3s-data-manual-v<version>.pdf
#   docs/manual/build.sh path/to/out.pdf
#
# The Markdown files stay the single source: each one is converted to Typst by
# pandoc (build/, not versioned) and the chapters are laid out with the EdgeMind
# report template (template/). Needs pandoc >= 3.1 and typst >= 0.12.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
BUILD="$HERE/build"

VERSION="$(sed -n 's/^version = "\(.*\)"/\1/p' "$ROOT/pyproject.toml")"
REPO_URL="https://github.com/edgemind-sas/cod3s-data"
REPO_REF="v$VERSION"
OUT="${1:-$HERE/cod3s-data-manual-v$VERSION.pdf}"

# Chapter order: source file (from the repository root) | label | title in the manual
CHAPTERS=(
  "docs/installation.md|installation|Installation"
  "docs/quickstart.md|quickstart|Getting started"
  "GETTING_STARTED.md|recipes|Recipes"
  "docs/glossary.md|glossary|Concepts and glossary"
  "docs/api-reference.md|reference|Components and configuration reference"
  "docs/observatory.md|observatory|Observatory"
  "examples/README.md|examples|Examples"
  "docs/architecture.md|architecture|Architecture decisions"
)

docs=""
for entry in "${CHAPTERS[@]}"; do
  IFS='|' read -r src label _ <<<"$entry"
  docs="${docs:+$docs,}$src=$label"
done

mkdir -p "$BUILD"
rm -f "$BUILD"/*.typ
: >"$BUILD/chapters.typ"
for entry in "${CHAPTERS[@]}"; do
  IFS='|' read -r src label title <<<"$entry"
  pandoc --from gfm --to typst --wrap=preserve \
    --lua-filter "$HERE/md2typ.lua" \
    --metadata doc_slug="$label" --metadata source_path="$src" \
    --metadata chapter_title="$title" --metadata manual_docs="$docs" \
    --metadata repo_url="$REPO_URL" --metadata repo_ref="$REPO_REF" \
    --output "$BUILD/$label.typ" "$ROOT/$src"
  echo "#include \"$label.typ\"" >>"$BUILD/chapters.typ"
done

# A link the filter could not place still points at a .md file.
if grep -n 'link("[^h#][^"]*\.md' "$BUILD"/*.typ; then
  echo "error: unresolved Markdown links above" >&2
  exit 1
fi

typst compile --root "$HERE" --font-path "$HERE/template/fonts" \
  --input version="$VERSION" --input repo="$REPO_URL" --input ref="$REPO_REF" \
  "$HERE/manual.typ" "$OUT"
echo "$OUT"
