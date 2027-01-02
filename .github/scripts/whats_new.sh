#!/usr/bin/env bash
# Writes the text under "What's new" on Google Play: the sentence that opens the
# notes of this version in CHANGELOG.md.
#
#   .github/scripts/whats_new.sh <folder>
set -euo pipefail

version=$(sed -n 's/^version: \([0-9.]*\).*/\1/p' app/pubspec.yaml)
text=$(awk -v title="## $version" '
  /^## / { inside = ($0 == title); next }
  inside && NF && !/^- / && !/^(Builds? .*, )?[A-Z][a-z]+ [0-9]+, [0-9]+\.$/ { print; exit }
' CHANGELOG.md)
if [ -z "$text" ]; then
  echo "::error::CHANGELOG.md says nothing about version $version."
  exit 1
fi
# Google Play takes 500 characters at most.
mkdir -p "$1"
printf '%s\n' "${text:0:500}" | tee "$1/whatsnew-en-US"
