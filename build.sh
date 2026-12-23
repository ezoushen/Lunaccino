#!/bin/bash
# Runs the tests, then builds build/Lunaccino.app.
set -euo pipefail
cd "$(dirname "$0")"
APP=build/Lunaccino.app
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc Power.swift tests/main.swift -o build/tests
build/tests
swiftc -O Power.swift main.swift -o "$APP/Contents/MacOS/Lunaccino"
cp Info.plist "$APP/Contents/Info.plist"
cp setup.sh "$APP/Contents/Resources/setup.sh"
cp Lunaccino.icns "$APP/Contents/Resources/Lunaccino.icns"
codesign --force --sign - "$APP"
echo "Built $PWD/$APP"
