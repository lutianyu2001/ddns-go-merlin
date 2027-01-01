#!/usr/bin/env bash
# Builds the Entware package of ddns-go-merlin for every architecture listed in upstream.conf.
#
# Usage: scripts/build-ipk.sh [<OUT_DIR>]
#   <OUT_DIR>  where the .ipk files go; default: dist/
#
# The version is `RELEASE_VERSION` when it is set (a tag, such as v0.1.0), else what `git describe` gives for the latest
# tag.
#
# Downloads upstream's release files into .cache/ (kept between runs), checks each against the
# SHA-256 recorded in upstream.conf, and writes ddns-go-merlin-<version>-<arch>.ipk. The same
# inputs give the same bytes: file times, owners and order inside the archives are fixed.
# What is marked Per project is this project's own.
set -euo pipefail

# Per project: the package's name, as in control/control.in. The architectures are those of `BINARIES` in upstream.conf.
NAME=ddns-go-merlin

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$root/dist}
version=${RELEASE_VERSION:-$(git -C "$root" describe --tags --match 'v[0-9]*' 2>/dev/null || echo v0.0.0)}
version=${version#v}
# opkg takes 0.1.0~rc.1, unlike 0.1.0-rc.1, for older than 0.1.0.
opkg_version=$(echo "$version" | sed -E 's/-(alpha|beta|rc|pre|preview|dev)/~\1/')
epoch=$(git -C "$root" log -1 --format=%ct 2>/dev/null || echo 1700000000)

mkdir -p "$out"
out=$(cd "$out" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

pack() { # <dir> <archive>: a tar.gz with fixed owners, times and order
	tar -C "$1" --sort=name --owner=0 --group=0 --numeric-owner --mode=go-w --mtime="@$epoch" -cf - . | gzip -n9 > "$2"
}

# Per project: upstream's release, and what of it every architecture needs.
# shellcheck source=/dev/null
. "$root/upstream.conf"
ARCHS=$(echo "$BINARIES" | awk 'NF {print $1}')
base=https://github.com/jeessy2/ddns-go
cache=$root/.cache
mkdir -p "$cache"

fetch() { # <url> <file> <sha256>
	if [ ! -f "$cache/$2" ]; then
		curl -fsSL -o "$cache/$2.part" "$1"
		mv "$cache/$2.part" "$cache/$2"
	fi
	echo "$3  $cache/$2" | sha256sum -c --quiet - || { echo "checksum mismatch: $2" >&2; exit 1; }
}

components_in() { # <ddns-go binary>: `<part> <version>` of everything upstream.conf's `COMPONENTS` is to list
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

for arch in $ARCHS; do
	dir=$work/$arch
	mkdir -p "$dir/data" "$dir/control" "$dir/ipk"

	# files/ holds what is installed, under its path on the router (files/opt/sbin/...).
	cp -a "$root/files/." "$dir/data/"
	# Per project: ddns-go for `$arch`, the page's scripts, and the licence texts of everything the package carries.
	read -r file sha < <(echo "$BINARIES" | awk -v arch="$arch" '$1 == arch {print $2, $3}')
	fetch "$base/releases/download/v$DDNS_GO_VERSION/$file" "$file" "$sha"
	mkdir -p "$dir/up" "$dir/yaml"
	tar -C "$dir/up" -xzf "$cache/$file" ddns-go LICENSE
	diff <(echo "$COMPONENTS" | awk 'NF {print $1, $2}' | sort -u) <(components_in "$dir/up/ddns-go") >&2 || {
		echo "$file: the parts compiled into ddns-go differ from \`COMPONENTS\` in upstream.conf" >&2; exit 1; }
	tar -C "$dir/up" -xzf "$cache/$src" --strip-components=2 "ddns-go-$DDNS_GO_VERSION/static/constant.js"
	tar -C "$dir/yaml" -xzf "$cache/$yaml" --strip-components=1 package/LICENSE package/dist/browser/js-yaml.umd.min.js
	share=$dir/data/opt/share/ddns-go-merlin
	mkdir -p "$dir/data/opt/lib/ddns-go-merlin" "$share/licenses"
	install -m 755 "$dir/up/ddns-go" "$dir/data/opt/lib/ddns-go-merlin/ddns-go"
	install -m 644 "$dir/up/constant.js" "$share/providers.js"
	install -m 644 "$dir/up/LICENSE" "$share/licenses/ddns-go.LICENSE"
	# The firmware's pages load require.js, and js-yaml would register with it instead of setting
	# `window.jsyaml`: the wrapper hides require.js's `define` from it.
	{ echo '(function (define) {'; cat "$dir/yaml/dist/browser/js-yaml.umd.min.js"; printf '\n})();\n'; } > "$share/js-yaml.js"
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
	install -m 644 "$dir/yaml/LICENSE" "$share/licenses/js-yaml.LICENSE"
	install -m 644 "$root/LICENSE" "$share/licenses/ddns-go-merlin.LICENSE"
	sed -i "s/@PKG_VERSION@/$version/" "$dir/data/opt/sbin/ddns-go-merlin"
	chmod 755 "$dir/data/opt/sbin/ddns-go-merlin" "$dir/data/opt/etc/init.d/S99ddns-go-merlin"
	chmod 644 "$share/page.asp" "$share/icon.svg" "$share/config-file.js" "$share/js-yaml.js"

	size=$(du -sb "$dir/data" | cut -f1)
	# Per project: `@DDNS_GO_VERSION@`.
	sed -e "s/@PKG_VERSION@/$opkg_version/" -e "s/@ARCH@/$arch/" -e "s/@INSTALLED_SIZE@/$size/" \
		-e "s/@DDNS_GO_VERSION@/$DDNS_GO_VERSION/" "$root/control/control.in" > "$dir/control/control"
	for script in preinst postinst prerm postrm; do
		[ ! -f "$root/control/$script" ] || install -m 755 "$root/control/$script" "$dir/control/"
	done

	pack "$dir/data" "$dir/ipk/data.tar.gz"
	pack "$dir/control" "$dir/ipk/control.tar.gz"
	echo 2.0 > "$dir/ipk/debian-binary"
	pack "$dir/ipk" "$out/$NAME-$version-$arch.ipk"
	echo "$out/$NAME-$version-$arch.ipk"
done
