#!/usr/bin/env bash
# Regenerates binary platform assets that are not committed to this repo
# (app icons, launch images, Gradle wrapper jar/scripts).
#
# Why: the initial scaffold was pushed through a text-only snapshot
# channel, so binary files could not be included. This script creates a
# throwaway Flutter project with the same org/project name and copies
# ONLY the binary/wrapper files into this repo. It never touches lib/,
# pubspec.yaml, or any committed text file.
#
# Usage (from repo root, Flutter on PATH):
#   bash tool/bootstrap_platform_assets.sh
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

flutter create \
  --platforms=android,ios,windows \
  --org com.powerkd \
  --project-name habit_tracker \
  "$tmp_dir/bootstrap" >/dev/null

cd "$tmp_dir/bootstrap"
# Binary assets + Gradle wrapper (text scripts, but gitignored upstream).
find android ios windows -type f \( -name '*.png' -o -name '*.ico' -o -name 'gradle-wrapper.jar' \
  -o -name 'gradlew' -o -name 'gradlew.bat' \) -print0 |
while IFS= read -r -d '' file; do
  mkdir -p "$repo_root/$(dirname "$file")"
  cp "$file" "$repo_root/$file"
  echo "restored $file"
done

chmod +x "$repo_root/android/gradlew" 2>/dev/null || true

# Replace the default Flutter icons copied above with the Daymark
# icon (generated, since binaries are not committed). Pure-stdlib
# Python; every CI runner image ships python3 or python.
if command -v python3 >/dev/null 2>&1; then
  python3 "$repo_root/tool/generate_icons.py"
elif command -v python >/dev/null 2>&1; then
  python "$repo_root/tool/generate_icons.py"
else
  echo "WARNING: python not found; keeping default Flutter icons" >&2
fi
echo "Done. Binary platform assets restored."
