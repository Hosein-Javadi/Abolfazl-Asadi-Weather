#!/usr/bin/env bash
set -euo pipefail

# Workers Builds can execute from either the repository root or this Flutter directory.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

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
"$FLUTTER_CMD" build web --release --no-wasm-dry-run

test -s build/web/index.html
test -s build/web/flutter_bootstrap.js
test -s build/web/main.dart.js
echo 'Cloudflare build output verified: build/web/index.html and Flutter scripts exist.'
