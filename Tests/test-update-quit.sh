#!/bin/bash
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd -P)"
if [ -f "$project/../.velin-workspace" ]; then cache="$project/../work"; else cache="$project/work"; fi
mkdir -p "$cache/swift-cache"
sources=()
for source in "$project"/Sources/*.swift; do
  if [ "${source##*/}" != 'VelinMain.swift' ]; then sources+=("$source"); fi
done
bin="$cache/velin-update-quit-tests"
xcrun swiftc -swift-version 5 -module-cache-path "$cache/swift-cache" -parse-as-library "${sources[@]}" "$project/Tests/UpdateQuitTests.swift" -framework SwiftUI -framework AppKit -framework Speech -framework AVFoundation -framework ScreenCaptureKit -framework Security -framework Carbon -framework PDFKit -framework QuartzCore -o "$bin"
python3 - "$bin" <<'PY'
import pathlib, subprocess, sys, tempfile
with tempfile.TemporaryDirectory(prefix='velin-quit-fixture-',dir='/private/tmp') as tmp:
 subprocess.run([sys.argv[1],tmp],check=True,timeout=15)
 assert (pathlib.Path(tmp)/'quit.txt').read_text()=='AppKit completed quit'
 print('PASS: AppKit completed a real updater-triggered quit.')
PY
