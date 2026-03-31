#!/usr/bin/env bash
# ingest-inspections.sh
# Moves inspection result files into data/incoming/inspection-results/
# Usage: ./scripts/ingest-inspections.sh [source-dir]
# Default source-dir: ~/Downloads/inspections

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TARGET_DIR="$PROJECT_ROOT/data/incoming/inspection-results"
SOURCE_DIR="${1:-"$HOME/Downloads/inspections"}"

mkdir -p "$TARGET_DIR"

if [ ! -d "$SOURCE_DIR" ]; then
  echo "Source directory not found: $SOURCE_DIR"
  echo "Usage: $0 [source-dir]"
  exit 1
fi

COUNT=0
for f in "$SOURCE_DIR"/inspection-*.json; do
  [ -f "$f" ] || continue
  FILENAME="$(basename "$f")"
  if [ -f "$TARGET_DIR/$FILENAME" ]; then
    echo "SKIP: $FILENAME already exists in target"
    continue
  fi
  cp "$f" "$TARGET_DIR/$FILENAME"
  echo "INGEST: $FILENAME"
  COUNT=$((COUNT + 1))
done

echo ""
echo "Ingested $COUNT inspection file(s) to $TARGET_DIR"
echo "Run 'ao workflow run construction-cycle' to process inspections."
