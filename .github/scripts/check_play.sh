#!/usr/bin/env bash
# Lists the tracks on Google Play, and stops if this version can't be uploaded to
# TRACK. It changes nothing there: it opens a draft of changes and throws it away.
#
#   TOKEN=... PACKAGE=... TRACK=... .github/scripts/check_play.sh
set -euo pipefail

api="https://androidpublisher.googleapis.com/androidpublisher/v3/applications/$PACKAGE/edits"

# Google's answer says why something failed, so show it. It has no secrets.
ask() {
  local answer
  answer=$(curl --silent --show-error --fail-with-body --retry 3 \
    --header "Authorization: Bearer $TOKEN" --header "Content-Type: application/json" \
    --request "$1" "$2" ${3:+--data "$3"}) || {
    echo "::error::Google Play said no: $(tr '\n' ' ' <<< "$answer")" >&2
    return 1
  }
  printf '%s' "$answer"
}

edit=$(ask POST "$api" '{}' | jq -er .id)
trap 'ask DELETE "$api/$edit" > /dev/null || true' EXIT
tracks=$(ask GET "$api/$edit/tracks")
bundles=$(ask GET "$api/$edit/bundles")

{
  echo "Connected to Google Play."
  echo
  echo "| Track | Releases |"
  echo "| --- | --- |"
  jq -r '.tracks[]? | "| \(.track) | \([.releases[]? |
    "\(.name // "no name") (\((.versionCodes // []) | join(", "))), \(.status)"] | join("; ")) |"' \
    <<< "$tracks"
  echo
  echo "Uploaded builds: $(jq -r '[.bundles[]?.versionCode] | sort | join(", ")' <<< "$bundles")"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"

[ "$TRACK" != "only check the connection" ] || exit 0

if ! jq -e --arg track "$TRACK" 'any(.tracks[]?; .track == $track)' <<< "$tracks" > /dev/null; then
  echo "::error::Google Play has no track called $TRACK. The list above has their names."
  exit 1
fi

build=$(app/tool/build_for_play.sh number)
if jq -e --argjson build "$build" 'any(.bundles[]?; .versionCode == $build)' <<< "$bundles" > /dev/null; then
  echo "::error::Build $build is already on Google Play. Raise the version in app/pubspec.yaml first."
  exit 1
fi
