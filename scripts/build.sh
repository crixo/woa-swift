#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

if xcodebuild -quiet build \
    -project src/WOA.xcodeproj \
    -scheme WOA \
    -configuration Debug \
    -destination 'platform=macOS' \
    -derivedDataPath build/DerivedData \
    CODE_SIGNING_ALLOWED=NO
then
    printf 'Build succeeded (exit code 0).\n'
else
    build_status=$?
    printf 'Build failed (exit code %s).\n' "$build_status" >&2
    exit "$build_status"
fi
