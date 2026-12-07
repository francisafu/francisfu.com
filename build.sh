#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$repo_dir"

if [[ $(uname -s) != Linux ]]; then
  echo "This build script currently supports Linux only." >&2
  exit 1
fi

case $(uname -m) in
  x86_64 | amd64)
    arch=amd64
    ;;
  aarch64 | arm64)
    arch=arm64
    ;;
  *)
    echo "Unsupported CPU architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

if [[ -n ${HUGO_VERSION:-} ]]; then
  tag="v${HUGO_VERSION#v}"
else
  latest_url=$(curl -fsSL -o /dev/null -w '%{url_effective}' \
    https://github.com/gohugoio/hugo/releases/latest)
  tag=${latest_url##*/}
fi

if [[ ! $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Could not determine a stable Hugo release (got: $tag)." >&2
  exit 1
fi

version=${tag#v}
archive="hugo_extended_${version}_linux-${arch}.tar.gz"
download_url="https://github.com/gohugoio/hugo/releases/download/${tag}"
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

printf 'Building with Hugo extended %s (linux-%s)\n' "$version" "$arch"
curl -fsSL "$download_url/$archive" -o "$work_dir/$archive"
curl -fsSL "$download_url/hugo_${version}_checksums.txt" \
  -o "$work_dir/checksums.txt"

(
  cd "$work_dir"
  grep -F "  $archive" checksums.txt | sha256sum -c -
)
tar -xzf "$work_dir/$archive" -C "$work_dir" hugo

"$work_dir/hugo" version
"$work_dir/hugo" --gc --minify "$@"
