#!/bin/sh
#
# Regenerates db/seed.sql from the app's bundled Swift fixtures, so the
# database and the app's offline data never drift apart.
#
# Works on macOS (Xcode's toolchain via xcrun) and on Linux (a swift.org
# toolchain on PATH), which is how CI keeps the committed seed in sync.
#
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$HERE/../../OpenParliament"
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

if command -v xcrun >/dev/null 2>&1; then
    SWIFTC="xcrun swiftc"
else
    SWIFTC="swiftc"
fi

# Top-level code is only allowed in a file named main.swift.
cp "$HERE/GenerateSeed.swift" "$BUILD/main.swift"
$SWIFTC -o "$BUILD/generate-seed" \
    "$BUILD/main.swift" \
    "$APP"/Models/*.swift \
    "$APP"/Data/Fixture.swift \
    "$APP"/Data/Sample*.swift \
    "$APP"/Support/Double+Formatting.swift

TZ=UTC "$BUILD/generate-seed" > "$HERE/../db/seed.sql"
echo "Wrote db/seed.sql"
