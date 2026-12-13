#!/usr/bin/env bash
# Snapshot meminfo lokal (bukan P90 Play). Untuk simulasi tekanan RAM
# di device USB sebelum / sesudah harden.
#
# Usage:
#   ./scripts/adb-memory-snapshot.sh [package] [serial]
# Default package: com.iamutaki.sambasku
set -euo pipefail

PKG="${1:-com.iamutaki.sambasku}"
SERIAL="${2:-}"
ADB=(adb)
if [[ -n "$SERIAL" ]]; then
  ADB=(adb -s "$SERIAL")
fi

if ! "${ADB[@]}" get-state >/dev/null 2>&1; then
  echo "No device (adb get-state failed)" >&2
  exit 1
fi

echo "=== device ==="
"${ADB[@]}" shell getprop ro.product.model
"${ADB[@]}" shell "cat /proc/meminfo | head -3"

echo "=== launch $PKG ==="
"${ADB[@]}" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 5

echo "=== dumpsys meminfo (foreground-ish) ==="
"${ADB[@]}" shell dumpsys meminfo "$PKG" | head -80

echo "=== TOTAL PSS / RSS (grep) ==="
"${ADB[@]}" shell dumpsys meminfo "$PKG" | rg -n "TOTAL PSS|TOTAL RSS|Java Heap|Native Heap|Graphics|Private Other|System|Unknown" || true

echo
echo "Note: angka ini 1 device / 1 sesi. Play P90 = agregat 28 hari di Console / fetch-play-memory-vitals.mjs"
