#!/usr/bin/env bash
# Builds the Entware package of ddns-go-merlin for every architecture listed in `upstream.conf`.
#
# Usage: scripts/build-ipk.sh [<OUT_DIR>]
#   <OUT_DIR>  where the .ipk files go; default: `dist/`
#
# The version is `RELEASE_VERSION` when it is set (a tag, such as v0.1.0), else what `git describe` gives for the latest
# tag.
#
# Downloads upstream's release files into `.cache/` (kept between runs), checks each against the
# SHA-256 recorded in `upstream.conf`, and writes `ddns-go-merlin-<version>-<arch>.ipk`. The same
# inputs give the same bytes: file times, owners and order inside the archives are fixed.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$root/dist}
cache=$root/.cache
version=${RELEASE_VERSION:-$(git -C "$root" describe --tags --match 'v[0-9]*' 2>/dev/null || echo v0.0.0)}
version=${version#v}
# opkg takes 0.1.0~rc.1, unlike 0.1.0-rc.1, for older than 0.1.0.
opkg_version=$(echo "$version" | sed -E 's/-(alpha|beta|rc|pre|preview|dev)/~\1/')
# shellcheck source=/dev/null
. "$root/upstream.conf"
epoch=$(git -C "$root" log -1 --format=%ct 2>/dev/null || echo 1700000000)
base=https://github.com/jeessy2/ddns-go

mkdir -p "$out" "$cache"
out=$(cd "$out" && pwd)

fetch() { # <url> <file> <sha256>
	if [ ! -f "$cache/$2" ]; then
		curl -fsSL -o "$cache/$2.part" "$1"
		mv "$cache/$2.part" "$cache/$2"
	fi
	echo "$3  $cache/$2" | sha256sum -c --quiet - || { echo "checksum mismatch: \`$2\`" >&2; exit 1; }
}

pack() { # <dir> <archive>: a tar.gz with fixed owners, times and order
	tar -C "$1" --sort=name --owner=0 --group=0 --numeric-owner --mode=go-w --mtime="@$epoch" -cf - . | gzip -n9 > "$2"
}

components_in() { # <ddns-go binary>: `<part> <version>` of everything `upstream.conf`'s `COMPONENTS` is to list
	{
		LC_ALL=C grep -aoP 'dep\t\S+\tv\S+' "$1" | cut -f2,3 | tr '\t' ' '
		LC_ALL=C grep -aoP 'go1\.\d+\.\d+' "$1" | sed 's/^go/go v/'
		LC_ALL=C grep -aoP 'Bootstrap v[0-9.]+' "$1" | sed 's/^B/b/'
		if grep -aq 'From https://css.gg' "$1"; then echo 'css.gg v2.0.0'; fi
	} | sort -u
}

src=ddns-go-$DDNS_GO_VERSION-src.tar.gz
fetch "$base/archive/refs/tags/v$DDNS_GO_VERSION.tar.gz" "$src" "$SOURCE_SHA256"
yaml=js-yaml-$JS_YAML_VERSION.tgz
fetch "https://registry.npmjs.org/js-yaml/-/$yaml" "$yaml" "$JS_YAML_SHA256"
echo "$COMPONENTS" | while read -r part _ url sha; do
	[ -z "$part" ] || fetch "$url" "license-$sha.txt" "$sha"
done

echo "$BINARIES" | while read -r arch file sha; do
	[ -n "$arch" ] || continue
	fetch "$base/releases/download/v$DDNS_GO_VERSION/$file" "$file" "$sha"
	work=$(mktemp -d)
	trap 'rm -rf "$work"' EXIT
	mkdir -p "$work/data" "$work/control" "$work/up" "$work/yaml" "$work/ipk"

	cp -a "$root/files/." "$work/data/"
	tar -C "$work/up" -xzf "$cache/$file" ddns-go LICENSE
	diff <(echo "$COMPONENTS" | awk 'NF {print $1, $2}' | sort -u) <(components_in "$work/up/ddns-go") >&2 || {
		echo "\`$file\`: the parts compiled into ddns-go differ from \`COMPONENTS\` in \`upstream.conf\`" >&2; exit 1; }
	tar -C "$work/up" -xzf "$cache/$src" --strip-components=2 "ddns-go-$DDNS_GO_VERSION/static/constant.js"
	tar -C "$work/yaml" -xzf "$cache/$yaml" --strip-components=1 package/LICENSE package/dist/browser/js-yaml.umd.min.js
	share=$work/data/opt/share/ddns-go-merlin
	mkdir -p "$work/data/opt/lib/ddns-go-merlin" "$share/licenses"
	install -m 755 "$work/up/ddns-go" "$work/data/opt/lib/ddns-go-merlin/ddns-go"
	install -m 644 "$work/up/constant.js" "$share/providers.js"
	install -m 644 "$work/up/LICENSE" "$share/licenses/ddns-go.LICENSE"
	# The firmware's pages load require.js, and js-yaml would register with it instead of setting
	# `window.jsyaml`: the wrapper hides require.js's `define` from it.
	{ echo '(function (define) {'; cat "$work/yaml/dist/browser/js-yaml.umd.min.js"; printf '\n})();\n'; } > "$share/js-yaml.js"
	{
		echo "The parts compiled into ddns-go $DDNS_GO_VERSION, each followed by its licence. The full text of the"
		echo "Apache License, Version 2.0, is in ddns-go-merlin.LICENSE beside this file."
		echo "$COMPONENTS" | while read -r part ver url sha; do
			[ -n "$part" ] || continue
			printf '\n%s\n%s %s\n%s\n\n' "$(printf '=%.0s' {1..80})" "$part" "$ver" "$url"
			cat "$cache/license-$sha.txt"
		done
	} > "$share/licenses/ddns-go-components.txt"
	chmod 644 "$share/licenses/ddns-go-components.txt"
	install -m 644 "$work/yaml/LICENSE" "$share/licenses/js-yaml.LICENSE"
	install -m 644 "$root/LICENSE" "$share/licenses/ddns-go-merlin.LICENSE"
	sed -i "s/@PKG_VERSION@/$version/" "$work/data/opt/sbin/ddns-go-merlin"
	chmod 755 "$work/data/opt/sbin/ddns-go-merlin" "$work/data/opt/etc/init.d/S99ddns-go-merlin"
	chmod 644 "$share/page.asp" "$share/icon.svg" "$share/config-file.js" "$share/js-yaml.js"

	size=$(du -sb "$work/data" | cut -f1)
	sed -e "s/@PKG_VERSION@/$opkg_version/" -e "s/@ARCH@/$arch/" -e "s/@INSTALLED_SIZE@/$size/" \
		-e "s/@DDNS_GO_VERSION@/$DDNS_GO_VERSION/" "$root/control/control.in" > "$work/control/control"
	install -m 755 "$root/control/postinst" "$root/control/prerm" "$work/control/"

	pack "$work/data" "$work/ipk/data.tar.gz"
	pack "$work/control" "$work/ipk/control.tar.gz"
	echo 2.0 > "$work/ipk/debian-binary"
	ipk=$out/ddns-go-merlin-$version-$arch.ipk
	pack "$work/ipk" "$ipk"
	rm -rf "$work"
	trap - EXIT
	echo "$ipk"
done
