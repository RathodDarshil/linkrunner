#!/usr/bin/env bash
# Fails when ios/LinkrunnerKit differs from its linkrunner-ios tag or another iOS pin disagrees with it.
set -euo pipefail

REPO_URL="${LINKRUNNER_IOS_REPO:-https://github.com/linkrunner-labs/linkrunner-ios.git}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENDORED="$ROOT/ios/LinkrunnerKit"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ ! -f "$VENDORED/VERSION" ]; then
  echo "missing $VENDORED/VERSION" >&2
  exit 1
fi
VERSION="$(tr -d '[:space:]' < "$VENDORED/VERSION")"
status=0

git clone --quiet --depth 1 --branch "$VERSION" "$REPO_URL" "$TMP/linkrunner-ios" 2>/dev/null
SRC="$TMP/linkrunner-ios/Sources/Linkrunner"

mkdir -p "$TMP/expected"
cp "$SRC"/*.swift "$TMP/expected/"
cp "$SRC/PrivacyInfo.xcprivacy" "$TMP/expected/"
printf '%s\n' "$VERSION" > "$TMP/expected/VERSION"

if ! diff -r "$TMP/expected" "$VENDORED"; then
  echo "ios/LinkrunnerKit does not match linkrunner-ios $VERSION. Run scripts/sync-ios-sdk.sh $VERSION" >&2
  status=1
fi

SPM_PIN="$(sed -n 's/.*linkrunner-ios\.git", exact: "\([^"]*\)".*/\1/p' "$ROOT/ios/linkrunner/Package.swift")"
if [ "$SPM_PIN" != "$VERSION" ]; then
  echo "ios/linkrunner/Package.swift pins linkrunner-ios exact '${SPM_PIN:-<none>}', expected '$VERSION'" >&2
  status=1
fi

if grep -n "LinkrunnerKit'" "$ROOT/ios/linkrunner.podspec" | grep -q "dependency"; then
  echo "ios/linkrunner.podspec must not depend on the LinkrunnerKit pod" >&2
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo "ios/LinkrunnerKit matches linkrunner-ios $VERSION and all pins agree"
fi
exit "$status"
