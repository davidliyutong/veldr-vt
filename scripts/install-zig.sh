#!/usr/bin/env bash
set -euo pipefail

WANT="0.17.1"
if command -v zig >/dev/null 2>&1 && [[ "$(zig version)" == "$WANT" ]]; then
  exit 0
fi

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64)
    URL="https://ziglang.org/download/0.17.1/zig-x86_64-linux-0.17.1.tar.xz"
    SHA="3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a"
    ;;
  Linux-aarch64|Linux-arm64)
    URL="https://ziglang.org/download/0.17.1/zig-aarch64-linux-0.17.1.tar.xz"
    SHA="a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795"
    ;;
  Darwin-arm64)
    URL="https://ziglang.org/download/0.17.1/zig-aarch64-macos-0.17.1.tar.xz"
    SHA="75f1bc7a1e9852f17ec9a0c1895f767c4ec56d46bc8a834920eece1d0359dd8d"
    ;;
  *)
    echo "Unsupported host for automatic Zig $WANT install: $(uname -s)-$(uname -m)" >&2
    exit 1
    ;;
esac

DEST="${ZIG_INSTALL_DIR:-$PWD/.zig-$WANT}"
if [[ ! -x "$DEST/zig" ]]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -sSfL -o "$tmp/zig.tar.xz" "$URL"
  if command -v sha256sum >/dev/null 2>&1; then
    echo "$SHA  $tmp/zig.tar.xz" | sha256sum -c - >/dev/null
  else
    echo "$SHA  $tmp/zig.tar.xz" | shasum -a 256 -c - >/dev/null
  fi
  mkdir -p "$DEST"
  tar -xJf "$tmp/zig.tar.xz" --strip-components=1 -C "$DEST"
fi
if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "$DEST" >> "$GITHUB_PATH"
fi
echo "$DEST"
