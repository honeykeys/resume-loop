#!/usr/bin/env bash
# panel.sh — one blind three-model review pass.
# Usage: bin/panel.sh <jd.txt> <resume.md> <outdir>
# Each model gets: screening prompt + JD + resume. No other context.
set -euo pipefail

JD_FILE="${1:?usage: panel.sh <jd.txt> <resume.md> <outdir>}"
RESUME_FILE="${2:?usage: panel.sh <jd.txt> <resume.md> <outdir>}"
OUTDIR="${3:?usage: panel.sh <jd.txt> <resume.md> <outdir>}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$OUTDIR"

PROMPT="$(cat "$ROOT/prompts/screen.txt")

Job description:

$(cat "$JD_FILE")

Resume:

$(cat "$RESUME_FILE")"

# Run from a context-free directory so no agent inherits workspace instructions.
SCRATCH="$(mktemp -d)"
trap 'rm -rf "$SCRATCH"' EXIT
cd "$SCRATCH"

echo "panel: claude..." >&2
command claude -p --system-prompt "You are a helpful assistant." <<<"$PROMPT" \
  > "$OUTDIR/claude.md" 2>"$OUTDIR/claude.err" &

echo "panel: codex..." >&2
codex exec --skip-git-repo-check "$PROMPT" \
  > "$OUTDIR/codex.md" 2>"$OUTDIR/codex.err" &

echo "panel: gemini..." >&2
agy -p "$PROMPT" --model "Gemini 3.1 Pro (High)" \
  > "$OUTDIR/gemini.md" 2>"$OUTDIR/gemini.err" &

wait
echo "panel: done → $OUTDIR/{claude,codex,gemini}.md" >&2
