#!/usr/bin/env bash
# Fetches the boar files, whose licence forbids sharing them raw, from a private
# Cloudflare R2 bucket with rclone, and checks them against
# tools/private_assets.sha256. Does nothing if they are already here.
#
# The rclone remote is "r2" (set up with `rclone config`, or by the
# RCLONE_CONFIG_R2_* variables, as CI does). BOAR_REMOTE overrides the source.
set -euo pipefail
cd "$(dirname "$0")/.."

if sha256sum --check --quiet --status tools/private_assets.sha256; then
	echo "fetch_assets: the files are already here"
	exit 0
fi
command -v rclone >/dev/null || { echo "fetch_assets: rclone is not installed" >&2; exit 1; }
remote=${BOAR_REMOTE:-r2:boar-life-assets}
while read -r _ path; do
	rclone copyto "$remote/${path#assets/}" "$path"
done < tools/private_assets.sha256
sha256sum --check tools/private_assets.sha256
