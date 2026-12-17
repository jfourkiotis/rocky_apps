#!/usr/bin/env bash
# Build one upstream app on Rocky Linux 9 and collect its tarball(s) in dist/.
set -euo pipefail

if [[ $# -ne 2 || ! "$1" =~ ^(figcraft|solidcraft)$ ]]; then
  echo "usage: $0 figcraft|solidcraft PATH_TO_SOURCE" >&2
  exit 2
fi

app="$1"
source_dir="$(cd "$2" && pwd)"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
if [[ ! -d "$source_dir/apps/$app" || ! -f "$source_dir/packaging/linux/package.sh" ]]; then
  echo "not a $app source checkout: $source_dir" >&2
  exit 1
fi
# shellcheck source=/dev/null
if [[ "$(. /etc/os-release && echo "${ID:-}")" != rocky || "$(. /etc/os-release && echo "${VERSION_ID%%.*}")" != 9 ]]; then
  echo "build must run on Rocky Linux 9 to guarantee its glibc compatibility floor" >&2
  exit 1
fi
if [[ "$(uname -m)" != x86_64 ]]; then
  echo "this package target is x86_64; found $(uname -m)" >&2
  exit 1
fi
if [[ "$app" == figcraft ]]; then
  if [[ ! -d "$source_dir/craft-fonts" ]]; then
    echo "checkout storytold/craft-fonts into $source_dir/craft-fonts before building" >&2
    exit 1
  fi
  export CRAFT_FONTS_DIR="$source_dir/craft-fonts"
  export CRAFT_FONTS_REQUIRED=1
fi

dist="$root/dist"
mkdir -p "$dist"
# The [0-9] keeps <app>-cli-<version> out of the main pattern; the Typst bundle is skipped by name.
shopt -s nullglob
find "$dist" -maxdepth 1 \( -name "$app-[0-9]*-linux-x86_64.tar.gz" -o -name "$app-cli-[0-9]*-linux-x86_64.tar.gz" \) \
  ! -name '*-typst-linux-*' -delete
export DIST="$dist"
export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$source_dir/target}"
/usr/bin/bash "$source_dir/packaging/linux/package.sh" --formats tar

archives=()
for file in "$dist/$app"-[0-9]*-linux-x86_64.tar.gz; do
  [[ "$file" == *-typst-linux-* ]] || archives+=("$file")
done
if [[ "${#archives[@]}" -ne 1 ]]; then
  echo "expected one $app Linux x86_64 tarball in $dist, found ${#archives[@]}" >&2
  exit 1
fi
# Not grep -q: it closes the pipe early, and pipefail would turn tar's SIGPIPE into a failure.
if ! tar -tzf "${archives[0]}" | grep -E "/bin/$app\$" >/dev/null; then
  echo "${archives[0]} does not contain bin/$app" >&2
  exit 1
fi
printf 'Built %s\n' "${archives[0]}"
