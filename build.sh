#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

COMMIT=cf5519b22f910ddc7885d2ef62deb94d38d43f22
REPO=https://github.com/ghostty-org/ghostty
FEATURES=-all,+render-state,+input-encode,+selection,+color,+formatter,+search,+grid-introspection

if ! command -v zig >/dev/null 2>&1 || [[ "$(zig version)" != 0.17.* ]]; then
  zig_dir=$(./scripts/install-zig.sh | tail -n 1)
  export PATH="$zig_dir:$PATH"
fi

src=${GHOSTTY_SRC:-.deps/ghostty}
if [[ -z "${GHOSTTY_SRC:-}" && ! -d "$src/.git" ]]; then
  echo "==> clone ghostty $COMMIT"
  mkdir -p .deps
  git init -q "$src"
  git -C "$src" fetch -q --depth 1 "$REPO.git" "$COMMIT"
  git -C "$src" -c advice.detachedHead=false checkout -q FETCH_HEAD
fi
got=$(git -C "$src" rev-parse HEAD)
if [[ "$got" != "$COMMIT" ]]; then
  echo "$src is at $got, expected $COMMIT" >&2
  exit 1
fi

echo "==> zig build ghostty-vt.wasm ($FEATURES)"
prefix=$(mktemp -d)
pkg=$(mktemp -d)
trap 'rm -rf "$prefix" "$pkg"' EXIT
(cd "$src" && zig build -Demit-lib-vt -Dtarget=wasm32-freestanding -Doptimize=ReleaseSmall "-Dvt-features=$FEATURES" --prefix "$prefix")

mkdir -p dist/release
cp "$prefix/bin/ghostty-vt.wasm" "$pkg/ghostty-vt.wasm"
cp "$src/LICENSE" "$pkg/LICENSE"
chmod 644 "$pkg/ghostty-vt.wasm" "$pkg/LICENSE"
tar -C "$pkg" -czf dist/release/veldr-vt-wasm.tar.gz ghostty-vt.wasm LICENSE
echo "    dist/release/veldr-vt-wasm.tar.gz ($(wc -c < "$pkg/ghostty-vt.wasm" | tr -d ' ') bytes wasm)"
