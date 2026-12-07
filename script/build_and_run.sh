#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="$ROOT/dist/Kalibrata.app"
BIN="$APP/Contents/MacOS/Kalibrata"

cd "$ROOT"
pkill -f "$BIN" >/dev/null 2>&1 || true
swift build --disable-sandbox
mkdir -p "$APP/Contents/MacOS"
cp "$(swift build --disable-sandbox --show-bin-path)/Kalibrata" "$BIN"
cp "$ROOT/script/Info.plist" "$APP/Contents/Info.plist"
codesign --force --sign "${KALIBRATA_SIGNING_IDENTITY:-Apple Development}" "$APP"

case "$MODE" in
  run) /usr/bin/open -n "$APP" ;;
  --verify) /usr/bin/open -n "$APP"; sleep 2; pgrep -f "$BIN" >/dev/null ;;
  --debug) lldb -- "$BIN" ;;
  --logs) /usr/bin/open -n "$APP"; /usr/bin/log stream --info --style compact --predicate 'process == "Kalibrata"' ;;
  --telemetry) /usr/bin/open -n "$APP"; /usr/bin/log stream --info --style compact --predicate 'subsystem == "com.kalibrata.app"' ;;
  *) echo "Kullanım: $0 [run|--verify|--debug|--logs|--telemetry]" >&2; exit 2 ;;
esac
