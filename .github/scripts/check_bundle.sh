#!/usr/bin/env bash
# Stops if a file for Google Play isn't signed with the upload key. Google Play
# knows that key and refuses every other one.
#
#   .github/scripts/check_bundle.sh app-release.aab
set -euo pipefail

# The fingerprint of the upload key's certificate. It is in every upload and is
# not secret.
expected="BE:4B:E9:0F:63:44:4F:D8:6F:BA:8A:E7:7F:E9:34:86:6D:7D:72:6A:E4:44:1C:72:9C:7F:6A:1E:40:A2:9B:C2"

signers=$(keytool -printcert -jarfile "$1" 2> /dev/null | sed -n 's/^[[:space:]]*SHA256: //p')
if [ "$signers" != "$expected" ]; then
  echo "::error::$1 is not signed with the upload key."
  exit 1
fi
echo "$1 is signed with the upload key."
