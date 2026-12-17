#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "usage: $0 PATH_TO_TYPST_BINARY OUTPUT_DIRECTORY [FIGCRAFT_VERSION]" >&2
  exit 2
fi

typst_bin="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
out="$(mkdir -p "$2" && cd "$2" && pwd)"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$(uname -s)" != Linux || "$(uname -m)" != x86_64 ]]; then
  echo "the portable bundle is for Linux x86_64" >&2
  exit 1
fi
if [[ "$("$typst_bin" --version)" != "typst 0.15.1 "* ]]; then
  echo "Typst 0.15.1 is required (official x86_64 musl build)" >&2
  exit 1
fi

version="${3:-0.20.0}"
name="figcraft-${version}-typst-linux-x86_64"
stage="$out/$name"
cache="$out/.typst-cache"
rm -rf "$stage" "$cache"
mkdir -p "$stage/bin" "$stage/docs" "$stage/licenses"
cp "$typst_bin" "$stage/bin/typst"
chmod 755 "$stage/bin/typst"
cp "$root/docs/showcase.typ" "$stage/docs/"
cp "$root/docs/slides-touying.typ" "$root/docs/slides-polylux.typ" "$stage/docs/"
cp "$root/docs/typst-modules.md" "$stage/docs/"
if [[ -n "${TYPST_LICENSE_DIR:-}" ]]; then
  cp "$TYPST_LICENSE_DIR"/LICENSE "$stage/licenses/"
fi

export XDG_CACHE_HOME="$cache"
"$typst_bin" compile "$stage/docs/showcase.typ" "$stage/showcase.pdf"
"$typst_bin" compile "$stage/docs/slides-touying.typ" "$stage/slides-touying.pdf"
"$typst_bin" compile "$stage/docs/slides-polylux.typ" "$stage/slides-polylux.pdf"
mkdir -p "$stage/cache/typst"
cp -R "$cache/typst/packages" "$stage/cache/typst/"
cat >"$stage/bin/figcraft-typst" <<'WRAPPER'
#!/usr/bin/env sh
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
export XDG_CACHE_HOME="$HERE/cache"
exec "$HERE/bin/typst" "$@"
WRAPPER
chmod 755 "$stage/bin/figcraft-typst"

cat >"$stage/README.txt" <<'README'
FigCraft Typst bundle for Linux x86_64

Use the bundled compiler and cached packages offline:
  ./bin/figcraft-typst compile docs/showcase.typ output.pdf

The upstream Typst musl CLI is statically linked for Linux portability.
Third-party packages are in cache/typst/packages/preview; see package
metadata and license files in each package directory.
README

archive="$out/$name.tar.gz"
tar -C "$out" -czf "$archive" "$name"
rm -rf "$stage" "$cache"
printf 'Built %s\n' "$archive"
