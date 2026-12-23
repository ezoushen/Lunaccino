#!/bin/bash
# Runs the tests, then builds build/StayUp.app.
set -euo pipefail
cd "$(dirname "$0")"
APP=build/StayUp.app
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc Power.swift tests/main.swift -o build/tests
build/tests
swiftc -O Power.swift main.swift -o "$APP/Contents/MacOS/StayUp"
cp Info.plist "$APP/Contents/Info.plist"
cp setup.sh "$APP/Contents/Resources/setup.sh"
cp StayUp.icns "$APP/Contents/Resources/StayUp.icns"
codesign --force --sign - "$APP"
echo "Built $PWD/$APP"
