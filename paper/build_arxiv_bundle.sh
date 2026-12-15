#!/usr/bin/env bash
# Package a clean, standalone arXiv source tarball (main.tex + main.bbl + figures/*.pdf)
# and verify it compiles cleanly in an isolated temp directory.
set -euo pipefail

PAPER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_TAR="${1:-${PAPER_DIR}/arxiv_bundle.tar.gz}"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

cd "$PAPER_DIR"
# Generate fresh main.bbl alongside main.pdf
tectonic --keep-intermediates main.tex >/dev/null

mkdir -p "$STAGE/figures"
cp main.tex main.bbl "$STAGE/"
cp figures/*.pdf "$STAGE/figures/"

# arXiv expects \bibliography{...} to resolve via main.bbl without needing ../literature/references.bib;
# verify standalone compilation inside $STAGE using only the bundled files.
(
  cd "$STAGE"
  tectonic main.tex >/dev/null
  rm -f main.pdf
)

tar -czf "$OUT_TAR" -C "$STAGE" main.tex main.bbl figures
# Clean up intermediate files in paper/ while keeping main.pdf intact
rm -f "${PAPER_DIR}/main.aux" "${PAPER_DIR}/main.bbl" "${PAPER_DIR}/main.blg" "${PAPER_DIR}/main.log" "${PAPER_DIR}/main.out"

echo "Built & verified arXiv bundle: $OUT_TAR"
tar -tzf "$OUT_TAR"
