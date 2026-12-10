#!/usr/bin/env bash
# Replaces the vendored iOS SDK in ios/LinkrunnerKit with the given linkrunner-ios tag.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 <linkrunner-ios tag>" >&2
  exit 1
fi

TAG="$1"
REPO_URL="${LINKRUNNER_IOS_REPO:-https://github.com/linkrunner-labs/linkrunner-ios.git}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/ios/LinkrunnerKit"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git clone --quiet --depth 1 --branch "$TAG" "$REPO_URL" "$TMP/linkrunner-ios" 2>/dev/null
SRC="$TMP/linkrunner-ios/Sources/Linkrunner"

rm -rf "$DEST"
mkdir -p "$DEST"
cp "$SRC"/*.swift "$DEST/"
cp "$SRC/PrivacyInfo.xcprivacy" "$DEST/"
printf '%s\n' "$TAG" > "$DEST/VERSION"

echo "Vendored linkrunner-ios $TAG into ios/LinkrunnerKit. Update the exact version in ios/linkrunner/Package.swift to match."
