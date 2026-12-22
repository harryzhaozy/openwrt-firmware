#!/usr/bin/env bash
set -euo pipefail
PROFILE="${1:-base}"
CONFIG="${2:-.config}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
case "$PROFILE" in
  base) LIST="$ROOT/config/packages-base.txt" ;;
  full) LIST="$ROOT/config/packages-full.txt" ;;
  *) echo "Unknown profile: $PROFILE (use base or full)" >&2; exit 2 ;;
esac
while IFS= read -r pkg || [[ -n "$pkg" ]]; do
  pkg="${pkg%%#*}"
  pkg="$(echo "$pkg" | xargs)"
  [[ -z "$pkg" ]] && continue
  printf 'CONFIG_PACKAGE_%s=y\n' "$pkg" >> "$CONFIG"
done < "$LIST"
