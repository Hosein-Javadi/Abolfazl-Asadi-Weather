#!/usr/bin/env bash
set -euo pipefail

if command -v flutter >/dev/null 2>&1; then
  FLUTTER_CMD="$(command -v flutter)"
else
  FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.4}"
  FLUTTER_DIR="${FLUTTER_DIR:-/tmp/flutter-sdk}"
  if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
    git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
  fi
  FLUTTER_CMD="$FLUTTER_DIR/bin/flutter"
fi

"$FLUTTER_CMD" config --enable-web
"$FLUTTER_CMD" pub get
"$FLUTTER_CMD" build web --release
