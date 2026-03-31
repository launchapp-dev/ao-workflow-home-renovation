#!/usr/bin/env bash
# ingest-daily-logs.sh
# Moves contractor daily log files from a source directory into data/daily-logs/
# Usage: ./scripts/ingest-daily-logs.sh [source-dir]
# Default source-dir: ~/Downloads/daily-logs

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TARGET_DIR="$PROJECT_ROOT/data/daily-logs"
SOURCE_DIR="${1:-"$HOME/Downloads/daily-logs"}"

mkdir -p "$TARGET_DIR"

if [ ! -d "$SOURCE_DIR" ]; then
  echo "Source directory not found: $SOURCE_DIR"
  echo "Usage: $0 [source-dir]"
  exit 1
fi

COUNT=0
for f in "$SOURCE_DIR"/*.json; do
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
echo "Ingested $COUNT daily log file(s) to $TARGET_DIR"
echo "Run 'ao workflow run construction-cycle' to process."
