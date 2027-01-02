#!/usr/bin/env bash
# Puts the key for Google Play where app/tool/build_for_play.sh looks for it.
#
#   KEY=... PASSWORD=... .github/scripts/get_upload_key.sh
set -euo pipefail

if [ -z "${KEY:-}" ] || [ -z "${PASSWORD:-}" ]; then
  echo "::error::Save the secrets PLAY_UPLOAD_KEY and PLAY_UPLOAD_KEY_PASSWORD, see README.md"
  exit 1
fi
umask 077
base64 --decode --ignore-garbage <<< "$KEY" > "$RUNNER_TEMP/upload.jks"
cat > app/android/key.properties <<PROPERTIES
storeFile=$RUNNER_TEMP/upload.jks
storePassword=$PASSWORD
keyAlias=upload
keyPassword=$PASSWORD
PROPERTIES

# A wrong paste should stop here, not after the long build.
if ! PASSWORD="$PASSWORD" keytool -list -alias upload -storepass:env PASSWORD \
    -keystore "$RUNNER_TEMP/upload.jks" > /dev/null 2>&1; then
  echo "::error::The secrets PLAY_UPLOAD_KEY and PLAY_UPLOAD_KEY_PASSWORD don't fit together. Paste both again."
  exit 1
fi
echo "The upload key is ready."
