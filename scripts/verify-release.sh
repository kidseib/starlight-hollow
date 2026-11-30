#!/usr/bin/env bash
# Verify that a published release can actually be downloaded by a stranger and
# that every byte matches SHA256SUMS.txt.
#
# The 0.1.5-beta.43 publish job failed here after creating the release and
# uploading every asset: the runner's own `gh release download` hit a transient
# CDN HTTP/2 stream error. A run that published successfully but could not read
# its bytes back should not be red. The download and checksum check is therefore
# bounded-retried with backoff. A genuinely missing asset or a bad checksum
# still fails: every retry re-downloads from scratch and checks the real bytes,
# and the script exits non-zero after the final attempt.
#
# Usage: bash scripts/verify-release.sh <tag> [directory]
# Env: RELEASE_VERIFY_ATTEMPTS (default 4), RELEASE_VERIFY_DELAY_SECONDS (5)

set -euo pipefail

TAG="${1:?usage: verify-release.sh <tag> [directory]}"
DIR="${2:-verified}"
ATTEMPTS="${RELEASE_VERIFY_ATTEMPTS:-4}"
DELAY="${RELEASE_VERIFY_DELAY_SECONDS:-5}"

if ! [[ "$ATTEMPTS" =~ ^[1-9][0-9]*$ ]]; then
  echo "::error::RELEASE_VERIFY_ATTEMPTS must be a positive integer, got '$ATTEMPTS'"
  exit 2
fi
if ! [[ "$DELAY" =~ ^[0-9]+$ ]]; then
  echo "::error::RELEASE_VERIFY_DELAY_SECONDS must be a whole number, got '$DELAY'"
  exit 2
fi

for attempt in $(seq 1 "$ATTEMPTS"); do
  echo "verify-release: downloading $TAG, attempt $attempt of $ATTEMPTS"
  # A failed attempt can leave a partial file behind. Start clean so every
  # attempt proves the exact published bytes, not a local survivor.
  rm -rf "$DIR"
  mkdir -p "$DIR"
  if gh release download "$TAG" --dir "$DIR" --clobber \
    && (cd "$DIR" && sha256sum -c SHA256SUMS.txt); then
    echo "verify-release: OK on attempt $attempt"
    echo "Verified:"
    ls -l "$DIR"
    exit 0
  fi
  if [ "$attempt" -lt "$ATTEMPTS" ]; then
    # Linear backoff: 5s, 10s, 15s. Long enough for a CDN edge to settle, short
    # enough that a real error is still reported within the job.
    wait=$((DELAY * attempt))
    echo "verify-release: attempt $attempt failed; retrying in ${wait}s"
    sleep "$wait"
  fi
done

echo "::error::Release $TAG failed asset verification after $ATTEMPTS attempts. A missing asset and a bad checksum both fail every retry; inspect the release assets."
exit 1
