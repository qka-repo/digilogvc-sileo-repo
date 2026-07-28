#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_dir"

test -s Packages
test -s Packages.gz
test -s Packages.bz2
test -s Packages.xz
test -s Release

package_count="$(grep -c '^Package:' Packages)"
deb_count="$(find pool -type f -name '*.deb' | wc -l | tr -d ' ')"

if [[ "$package_count" != "$deb_count" ]]; then
  echo "Packages contains $package_count entries, but pool has $deb_count .deb files." >&2
  exit 1
fi

while IFS= read -r filename; do
  test -f "$filename" || {
    echo "Missing package referenced by Packages: $filename" >&2
    exit 1
  }
done < <(sed -n 's/^Filename: //p' Packages)

grep -q '^Architectures: .*iphoneos-arm64' Release
grep -q '^SHA256:' Release

while read -r checksum expected_size filename; do
  echo "$checksum  $filename" | sha256sum --check --status
  actual_size="$(wc -c < "$filename" | tr -d ' ')"
  if [[ "$actual_size" != "$expected_size" ]]; then
    echo "Size mismatch for $filename: expected $expected_size, got $actual_size." >&2
    exit 1
  fi
done < <(awk '
  /^SHA256:/ { in_sha256=1; next }
  in_sha256 && /^[A-Za-z][A-Za-z0-9-]*:/ { exit }
  in_sha256 && NF == 3 { print $1, $2, $3 }
' Release)

echo "Verified $package_count package entries and Release checksums."
