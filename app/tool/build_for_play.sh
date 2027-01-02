#!/bin/sh
# Builds the signed file to upload to Google Play:
#
#   app/tool/build_for_play.sh test|public
#
# With "number" it builds nothing and only says the build number.
#
# "test" is for the closed test, where players can send their results.
#
# Needs app/android/key.properties, which must never be in the repository:
#
#   storeFile=/where/the/key/is.jks
#   storePassword=...
#   keyAlias=upload
#   keyPassword=...
set -eu
cd "$(dirname "$0")/.."

# Google Play wants a higher number each time: 1.0.2 becomes 10002.
version=$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)
build=$(echo "$version" | awk -F. '{ print $1 * 10000 + $2 * 100 + $3 }')

case "${1:-}" in
  test) is_test=true ;;
  public) is_test=false ;;
  number) echo "$build"; exit ;;
  *) echo "Say which one: test or public." >&2; exit 2 ;;
esac

ORG_GRADLE_PROJECT_signPrivately=true flutter build appbundle --release \
  --dart-define "TEST_BUILD=$is_test" --build-number "$build"
echo "Version $version, build $build, is ready to upload."
