#!/usr/bin/env bash
# Turns a directory of .ipk files into an opkg feed: writes `Packages` and `Packages.gz` beside them.
#
# Usage: scripts/make-feed.sh <FEED_DIR>
#   <FEED_DIR>  a directory holding the .ipk files, of every architecture: opkg takes the one for its router
set -euo pipefail

dir=${1:?usage: scripts/make-feed.sh <FEED_DIR>}
cd "$dir"
: > Packages
for ipk in *.ipk; do
	[ -f "$ipk" ] || { echo "no \`.ipk\` files in \`$dir\`" >&2; exit 1; }
	tar -xzOf "$ipk" ./control.tar.gz | tar -xzOf - ./control | sed '/^$/d' >> Packages
	{
		echo "Filename: $ipk"
		echo "Size: $(stat -c %s "$ipk")"
		echo "SHA256sum: $(sha256sum "$ipk" | cut -d' ' -f1)"
		echo
	} >> Packages
done
gzip -n9 -c Packages > Packages.gz
echo "$dir/Packages.gz"
