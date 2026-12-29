#!/usr/bin/env bash
# Gives every version in CHANGELOG.md its own release, with its notes and its
# install file. Versions that already have a release are left alone.
#
# A version names its build ("Build 8, December 23, 2026."). A version without
# a build gets the newest build of this branch that passed all checks. Work on
# other branches can carry the same version number, and isn't released yet.
set -euo pipefail

runs="repos/$GITHUB_REPOSITORY/actions/workflows/checks.yml/runs"
runs+="?branch=$GITHUB_REF_NAME&per_page=100"

# A stranger's copy of this repository can have a branch with the same name, and
# its pull request a build of its own. Such a build must never be released.
ours=".workflow_runs[] | select(.event != \"pull_request\""
ours+=" and .head_repository.full_name == \"$GITHUB_REPOSITORY\")"

# The text below the title of a version.
notes_of() {
  awk -v title="## $1" '
    /^## / { inside = ($0 == title); next }
    inside { print }
  ' CHANGELOG.md
}

# The oldest first, so that GitHub calls the newest one the latest.
for version in $(sed -n 's/^## //p' CHANGELOG.md | tac); do
  if gh release view "v$version" > /dev/null 2>&1; then
    echo "$version already has a release."
    continue
  fi

  notes=$(notes_of "$version")
  build=$(sed -nE 's/^Builds? ([0-9]+ to )?([0-9]+),.*/\2/p' <<< "$notes")
  if [[ -n "$build" ]]; then
    query="$ours | select(.run_number == $build)"
  else
    query="[$ours | select(.conclusion == \"success\")][0]"
  fi
  read -r run build commit < <(
    gh api "$runs" \
      --jq "$query | \"\(.id) \(.run_number) \(.head_sha)\""
  )

  # A build that calls itself something else is the wrong one. The first
  # builds were made before the app had its version numbers.
  inside=$(git show "$commit:app/pubspec.yaml" |
    sed -nE 's/^version: ([0-9.]+).*/\1/p')
  if [[ "$inside" != "$version" && "$inside" != 0.1.0 ]]; then
    echo "::error::Build $build is version $inside, not $version."
    exit 1
  fi

  # GitHub refuses to tag a commit whose workflows differ from the newest ones,
  # so such a version is tagged here, and its notes say where it came from.
  target=$commit
  git diff --quiet "$commit" HEAD -- .github/workflows || target=$GITHUB_SHA

  folder=$(mktemp -d)
  gh run download "$run" --name brain-crown-android --dir "$folder"
  file="$folder/brain-crown-$version.apk"
  mv "$folder/brain-crown.apk" "$file"
  .github/scripts/check_key.sh "$file"
  gh release create "v$version" "$file" \
    --target "$target" \
    --title "Brain Crown ${version%.0} (build $build)" \
    --notes "$notes

For testing only. Needs Android 11 or newer. Installs over an older version and keeps your progress, but versions up to 1.0.0 have another key, so remove those first. Built from $commit."
  echo "Published $version, build $build." | tee -a "$GITHUB_STEP_SUMMARY"
done
