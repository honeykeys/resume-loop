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

# COMPACT=1 renders the one-pager profile (10.2pt, tight margins and block spacing).
# FONTSIZE / MARGIN env vars override either profile's defaults.
if [[ "${COMPACT:-0}" == "1" ]]; then
  FS="${FONTSIZE:-10.2pt}"; MX="${MARGIN:-0.6in}"; MY="${MARGIN:-0.5in}"
  HEADER='#set text(hyphenate: false)
#set block(spacing: 0.55em)
#show heading: set block(above: 0.85em, below: 0.4em)
#show heading.where(level: 1): set text(size: 14.5pt)
#show heading.where(level: 2): set text(size: 11pt)'
else
  FS="${FONTSIZE:-11pt}"; MX="${MARGIN:-0.7in}"; MY="${MARGIN:-0.7in}"
  HEADER='#set text(hyphenate: false)'
fi

pandoc "$RESUME" \
  --pdf-engine=typst \
  -V mainfont="New Computer Modern" \
  -V fontsize="$FS" \
  -V margin-x="$MX" -V margin-y="$MY" \
  -V header-includes="$HEADER" \
  -o "$OUT"

# One-pagers must actually be one page.
if [[ "${COMPACT:-0}" == "1" ]] && command -v pdfinfo >/dev/null; then
  PAGES="$(pdfinfo "$OUT" | awk '/^Pages:/{print $2}')"
  if [[ "$PAGES" != "1" ]]; then
    echo "FAIL: compact render produced $PAGES pages (must be 1) — trim content" >&2
    exit 1
  fi
fi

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
