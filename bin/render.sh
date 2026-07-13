#!/usr/bin/env bash
# render.sh — deterministic Markdown → PDF + parse certification.
# No language model anywhere in this path. Content renders byte-faithful or the build fails.
# Usage: bin/render.sh <resume.md> [must-survive.txt]
#   must-survive.txt: one string per line that MUST appear verbatim in the PDF's
#   extracted text layer (name, email, key numbers). Defaults alongside the resume
#   as <resume>.keywords.txt if present.
set -euo pipefail

RESUME="${1:?usage: render.sh <resume.md> [must-survive.txt]}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="$(basename "$RESUME" .md)"
OUT="$ROOT/out/$BASE.pdf"
KEYWORDS="${2:-${RESUME%.md}.keywords.txt}"

mkdir -p "$ROOT/out"

pandoc "$RESUME" \
  --pdf-engine=typst \
  -V mainfont="New Computer Modern" \
  -V fontsize=11pt \
  -V margin-x=0.7in -V margin-y=0.7in \
  -V header-includes='#set text(hyphenate: false)' \
  -o "$OUT"

echo "render: $OUT" >&2

# ── Parse certification ────────────────────────────────────────────────
TEXT="$(pdftotext "$OUT" -)"

if [[ -z "${TEXT// /}" ]]; then
  echo "FAIL: extracted text layer is empty — PDF is not parseable" >&2
  exit 1
fi

FAILED=0
if [[ -f "$KEYWORDS" ]]; then
  while IFS= read -r kw; do
    [[ -z "$kw" ]] && continue
    if ! grep -qF -- "$kw" <<<"$TEXT"; then
      echo "FAIL: must-survive string missing from text layer: '$kw'" >&2
      FAILED=1
    fi
  done < "$KEYWORDS"
else
  echo "note: no must-survive file ($KEYWORDS) — only checked non-empty extraction" >&2
fi

if [[ "$FAILED" -eq 1 ]]; then
  echo "PARSE CERTIFICATION: FAIL" >&2
  exit 1
fi
echo "PARSE CERTIFICATION: PASS" >&2
