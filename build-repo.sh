#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo_dir"

# shellcheck source=repo.conf
source repo.conf

for command_name in apt-ftparchive gzip bzip2 xz; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Missing command: $command_name" >&2
    exit 1
  fi
done

if ! find pool -type f -name '*.deb' -print -quit | grep -q .; then
  echo "No .deb packages found in pool/." >&2
  exit 1
fi

rm -f Packages Packages.gz Packages.bz2 Packages.xz Packages.zst Release InRelease Release.gpg

echo "Generating Packages indexes..."
apt-ftparchive packages pool > Packages
gzip -c9 Packages > Packages.gz
bzip2 -c9 Packages > Packages.bz2
xz -c9 Packages > Packages.xz
if command -v zstd >/dev/null 2>&1; then
  zstd -q -c19 Packages > Packages.zst
fi

echo "Generating Release metadata..."
apt-ftparchive \
  -o "APT::FTPArchive::Release::Origin=$REPO_ORIGIN" \
  -o "APT::FTPArchive::Release::Label=$REPO_LABEL" \
  -o "APT::FTPArchive::Release::Suite=$REPO_SUITE" \
  -o "APT::FTPArchive::Release::Version=$REPO_VERSION" \
  -o "APT::FTPArchive::Release::Codename=$REPO_CODENAME" \
  -o "APT::FTPArchive::Release::Architectures=$REPO_ARCHITECTURES" \
  -o "APT::FTPArchive::Release::Components=$REPO_COMPONENTS" \
  -o "APT::FTPArchive::Release::Description=$REPO_DESCRIPTION" \
  release . > Release.tmp
mv Release.tmp Release

echo "Repository metadata generated."
