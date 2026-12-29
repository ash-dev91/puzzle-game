#!/usr/bin/env bash
# Stops if an install file is signed with the key in the repository. Anyone has
# that key, so anyone could make an update for such a file:
#
#   .github/scripts/check_key.sh brain-crown.apk
set -euo pipefail

tools=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)
signers=$("$tools/apksigner" verify --print-certs "$1")
public=$(keytool -exportcert -alias testing -storepass android \
  -keystore app/android/app/testing.keystore 2> /dev/null | sha256sum | cut -d ' ' -f 1)

# Without a fingerprint on both sides, there is nothing to compare.
grep -qE 'SHA-256 digest: [0-9a-f]{64}$' <<< "$signers"
[[ "$public" =~ ^[0-9a-f]{64}$ ]]
if grep -q "$public" <<< "$signers"; then
  echo "::error::$1 is signed with the public testing key."
  exit 1
fi
echo "$1 has a private key."
