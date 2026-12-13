#!/usr/bin/env bash
# Runs the backend script against a fake router in a temporary directory.
#
# Usage: tests/run.sh
#
# The firmware's commands (nvram, cru, mount, umount, logger, ddns_custom_updated) are stand-ins
# that record or imitate what the real ones do; ddns-go is a stand-in that sleeps. What the test
# checks is what the script leaves on disk: the hooks, the menu, the settings, ddns-go's
# configuration and the state file the page reads.
# tests/cloudflare.js stands in for curl and answers as Cloudflare's API does.
# tests/import.js then checks how the page reads a configuration file of ddns-go's own.
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d)
trap '[ -f "$t/opt/var/run/ddns-go-merlin.pid" ] && kill "$(cat "$t/opt/var/run/ddns-go-merlin.pid")" 2>/dev/null; rm -rf "$t"' EXIT
fails=0
check() { # <what> <command...>
	if "${@:2}" > /dev/null 2>&1 < /dev/null; then echo "ok    $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi
}

mkdir -p "$t"/{bin,opt/sbin,opt/share/ddns-go-merlin,opt/lib/ddns-go-merlin,www/user,www/require/modules,jffs/addons,jffs/scripts,tmp,sbin}
cp "$root/files/opt/sbin/ddns-go-merlin" "$t/opt/sbin/"
cp "$root/files/opt/share/ddns-go-merlin/"* "$t/opt/share/ddns-go-merlin/"
echo 'const DNS_PROVIDERS = {};' > "$t/opt/share/ddns-go-merlin/providers.js"
printf '#!/bin/sh\n[ "$1" = -v ] && { echo v0.0.0-test; exit 0; }\nwhile :; do sleep 1; done\n' > "$t/opt/lib/ddns-go-merlin/ddns-go"

cat > "$t/www/require/modules/menuTree.js" <<'MENU'
define(function(){
var menuTree = {
list: [
{
menuName: "LAN",
index: "menu_LAN",
tab: [
{url: "Advanced_LAN_Content.asp", tabName: "LAN"},
{url: "NULL", tabName: "__INHERIT__"}
]
},
{
menuName: "WAN",
index: "menu_WAN",
tab: [
{url: "Advanced_WAN_Content.asp", tabName: "WAN"},
{url: "NULL", tabName: "__INHERIT__"}
]
},
{
menuName: "IPv6",
index: "menu_IPv6",
tab: [
{url: "Advanced_IPv6_Content.asp", tabName: "IPv6"},
{url: "NULL", tabName: "__INHERIT__"}
]
},
]
};
return menuTree;
});
MENU

cat > "$t/helper.sh" <<'HELPER'
am_get_webui_page() {
	am_webui_page="none"
	for i in 1 2 3; do
		page="$DGM_WWW/user/user$i.asp"
		if [ -f "$page" ] && [ "$(md5sum < "$1")" = "$(md5sum < "$page")" ]; then am_webui_page="user$i.asp"; return
		elif [ "$am_webui_page" = "none" ] && [ ! -f "$page" ]; then am_webui_page="user$i.asp"; fi
	done
}
HELPER
echo other > "$t/www/user/user1.asp"   # another addon holds the first slot

stub() { printf '#!/bin/sh\n%s\n' "$2" > "$t/bin/$1"; chmod +x "$t/bin/$1"; }
stub nvram 'case "$2" in wan0_ifname) echo eth0 ;; wan0_proto) echo dhcp ;; ddns_enable_x) echo 1 ;; ddns_server_x) echo CUSTOM ;; ddns_hostname_x) echo host.example.com ;; esac'
stub cru "echo \"\$@\" >> $t/cru.log"
stub logger 'exit 0'
stub umount 'exit 0'
stub mount 'cp "$3" "$4"'
stub ddns_custom_updated "echo \"\$1\" > $t/ddns_custom_updated"
chmod +x "$t/opt/sbin/ddns-go-merlin" "$t/opt/lib/ddns-go-merlin/ddns-go"
sed -i "s#/sbin/ddns_custom_updated#ddns_custom_updated#g" "$t/opt/sbin/ddns-go-merlin"

export TZ=EST5DST,M3.2.0/2,M11.1.0/2   # as the firmware sets it
export PATH="$t/bin:$PATH" DGM_OPT="$t/opt" DGM_WWW="$t/www" DGM_JFFS="$t/jffs" DGM_TMP="$t/tmp" DGM_HELPER="$t/helper.sh"
dgm="$t/opt/sbin/ddns-go-merlin"
state="$t/www/user/ddns-go-merlin/state.js"
settings="$t/opt/etc/ddns-go-merlin/settings.json"
custom="$t/jffs/addons/custom_settings.txt"
menu="$t/www/require/modules/menuTree.js"

send() { # <request id> <settings JSON>: what the page's Apply leaves in the custom settings
	local data i=0
	data=$(printf '%s' "$2" | base64 -w0 | tr '+/' '-_' | tr -d '=')
	sed -i '/^ddnsgo_/d' "$custom" 2>/dev/null
	echo "ddnsgo_req $1" >> "$custom"
	while [ -n "$data" ]; do echo "ddnsgo_d$i ${data:0:100}" >> "$custom"; data=${data:100}; i=$((i + 1)); done
	sh "$dgm" service-event start ddnsgomerlinsave < /dev/null
}
entry() { # <merlinid> <secret> <provider>
	jq -n --arg id "$1" --arg secret "$2" --arg p "${3:-cloudflare}" '{merlinid: $id, name: "home",
		ipv4: {enable: true, gettype: "netInterface", netinterface: "eth0", url: "", cmd: "", domains: ["a.example.com", ""]},
		ipv6: {enable: false, gettype: "bogus", domains: []},
		dns: {name: $p, id: "", secret: $secret, extparam: ""}, ttl: "", httpinterface: ""}'
}
page_settings() { # <enabled> <firmware_ddns> <entry JSON>...
	jq -n --argjson on "$1" --argjson fw "$2" --argjson e "$(printf '%s\n' "${@:3}" | jq -s .)" \
		'{merlin: {enabled: $on, interval: 5, skipverify: true, dns: "1.1.1.1", firmware_ddns: $fw}, ddns: {dnsconf: $e, lang: "en"}}'
}

echo 'skynet_x keep-me' > "$custom"
printf '#!/bin/sh\necho dummy\n' > "$t/jffs/scripts/ddns-start"
printf '#!/bin/sh\ncase "$2" in other) : ;; esac # other addon' > "$t/jffs/scripts/service-event"   # no final newline

sh "$dgm" boot < /dev/null
check "boot: page takes the first free slot" test -f "$t/www/user/user2.asp"
check "boot: the other addon's page is untouched" grep -qx other "$t/www/user/user1.asp"
check "boot: the scripts an import needs are served" bash -c "cd '$t/www/user/ddns-go-merlin' && grep -q . import.js && [ -L js-yaml.js ]"
check "boot: menu entry follows the WAN entry" bash -c "awk '/menu_WAN/{w=NR} /menu_DDNSGo/{d=NR} /menu_IPv6/{v=NR} END{exit !(w<d && d<v)}' '$menu'"
check "boot: menu entry points at the page" grep -q 'url: "user2.asp", tabName: "DDNS-Go"' "$menu"
check "boot: the menu is still valid JavaScript with four entries" node -e "let m; global.define = f => { m = f(); }; require('$menu'); if (m.list.length !== 4 || m.list[2].index !== 'menu_DDNSGo') process.exit(1)"
check "boot: service-event hook added on its own line" bash -c "[ \$(grep -c . '$t/jffs/scripts/service-event') = 3 ] && grep -q 'other addon\$' '$t/jffs/scripts/service-event'"
check "boot: state is valid JSON, ddns-go off, firmware DDNS option on" jq -e '.running == false and .settings.merlin.enabled == false and .settings.merlin.firmware_ddns == true and .wan_if == "eth0"' "$state"
check "boot: ddns-start left alone while ddns-go is disabled" grep -qx 'echo dummy' "$t/jffs/scripts/ddns-start"
sh "$dgm" boot < /dev/null
check "second boot: one menu entry, one page, one hook" bash -c "[ \$(grep -c menu_DDNSGo '$menu') = 2 ] && [ ! -e '$t/www/user/user3.asp' ] && [ \$(grep -c ddns-go-merlin '$t/jffs/scripts/service-event') = 1 ]"

send r1 "$(page_settings true true "$(entry e1 s3cret)")"
check "save: request confirmed" jq -e '.req == "r1" and .ok == true and .running == true' "$state"
check "save: values normalized" jq -e '.merlin.interval == 30 and .ddns.dnsconf[0].ipv4.domains == ["a.example.com"] and .ddns.dnsconf[0].ipv6.gettype == "netInterface" and .ddns.lang == "en"' "$settings"
check "save: the page never gets the secret back" jq -e '.settings.ddns.dnsconf[0] | .dns.secret == "" and .hassecret == true' "$state"
check "save: no secret anywhere under www" bash -c "! grep -rq s3cret '$t/www'"
check "save: ddns-go's configuration" jq -e '. == {dnsconf: [{name: "home", ipv4: {enable: true, gettype: "netInterface", url: "", netinterface: "eth0", cmd: "", domains: ["a.example.com"]}, ipv6: {enable: false, gettype: "netInterface", url: "", netinterface: "", cmd: "", domains: [], ipv6reg: ""}, dns: {name: "cloudflare", id: "", secret: "s3cret", extparam: ""}, ttl: "", httpinterface: ""}], webhook: {webhookurl: "", webhookrequestbody: "", webhookheaders: ""}, lang: "en", user: {username: "", password: ""}, notallowwanaccess: true}' "$t/opt/etc/ddns-go-merlin/ddns-go.json"
check "save: settings readable by the owner alone" bash -c "[ \$(stat -c %a '$settings') = 600 ] && [ \$(stat -c %a '$t/opt/etc/ddns-go-merlin/ddns-go.json') = 600 ]"
check "save: ddns-go started with the settings' options" bash -c "tr '\\0' ' ' < /proc/\$(cat '$t/opt/var/run/ddns-go-merlin.pid')/cmdline | grep -q -- '-noweb -c .*ddns-go.json -f 30 -skipVerify -dns 1.1.1.1'"
check "save: ddns-go runs without the firmware's TZ" bash -c "p=\$(cat '$t/opt/var/run/ddns-go-merlin.pid') && grep -qz '^DDNS_GO_DAEMON=1' /proc/\$p/environ && ! grep -qz '^TZ=' /proc/\$p/environ"
check "save: data chunks removed, other addons' settings kept" bash -c "! grep -q '^ddnsgo_d' '$custom' && grep -qx 'skynet_x keep-me' '$custom'"
check "save: ddns-start taken over, the old one kept aside" bash -c "grep -q '# ddns-go-merlin' '$t/jffs/scripts/ddns-start' && grep -qx 'echo dummy' '$t/jffs/scripts/ddns-start.before-ddns-go-merlin'"
sh "$t/jffs/scripts/ddns-start" 1.2.3.4 < /dev/null
check "ddns-start reports success while ddns-go runs" grep -qx 1 "$t/ddns_custom_updated"

send r2 "$(page_settings true true "$(entry e1 "") $(entry e2 "")")"
check "save again: an empty secret keeps the saved one, a new entry has none" jq -e '[.ddns.dnsconf[].dns.secret] == ["s3cret", ""]' "$settings"

before=$(cat "$settings")
sed -i '/^ddnsgo_/d' "$custom"; printf 'ddnsgo_req r3\nddnsgo_d0 bm90IGpzb24\n' >> "$custom"
sh "$dgm" service-event start ddnsgomerlinsave < /dev/null
check "bad data: refused, settings unchanged" bash -c "jq -e '.req == \"r3\" and .ok == false and (.error | length > 0)' '$state' && [ \"\$(cat '$settings')\" = '$before' ]"

send r4 "$(page_settings false true "$(entry e1 "")")"
check "disable: ddns-go stopped, ddns-start put back" bash -c "jq -e '.running == false' '$state' && grep -qx 'echo dummy' '$t/jffs/scripts/ddns-start' && [ ! -e '$t/jffs/scripts/ddns-start.before-ddns-go-merlin' ]"
sh "$t/opt/sbin/ddns-go-merlin" ddns-start < /dev/null
check "ddns-start reports failure while ddns-go is off" grep -qx 0 "$t/ddns_custom_updated"

send r4b "$(page_settings true false "$(entry e1 "")")"
check "option off: ddns-go runs, ddns-start stays the old one" bash -c "jq -e '.running == true' '$state' && grep -qx 'echo dummy' '$t/jffs/scripts/ddns-start'"
# Removing the DNS records: curl is tests/cloudflare.js, which answers as Cloudflare does.
export CLOUDFLARE="$t/cloudflare.json"
stub curl "exec node '$root/tests/cloudflare.js' \"\$@\""
cloudflare_db() { # [<jq program changing it>]
	jq -n '{token: "s3cret", zones: {"example.com": "z1", "example.org": "z2", "sub.example.org": "z3"}, records: [
		{id: "r1", zone: "z1", type: "A", name: "a.example.com", content: "192.0.2.1"},
		{id: "r2", zone: "z1", type: "AAAA", name: "a.example.com", content: "2001:db8::1"},
		{id: "r3", zone: "z1", type: "A", name: "other.example.com", content: "192.0.2.9"},
		{id: "r4", zone: "z1", type: "MX", name: "a.example.com", content: "mail.example.com"},
		{id: "r5", zone: "z2", type: "AAAA", name: "deep.sub.example.org", content: "2001:db8::1"},
		{id: "r6", zone: "z3", type: "AAAA", name: "deep.sub.example.org", content: "2001:db8::2"},
		{id: "r7", zone: "z1", type: "AAAA", name: "xn--fiq228c.xn--bcher-kva.example.com", content: "2001:db8::1"},
		{id: "r8", zone: "z1", type: "AAAA", name: "c.example.com", content: "2001:db8::1", comment: "home 1"},
		{id: "r9", zone: "z1", type: "AAAA", name: "c.example.com", content: "2001:db8::7", comment: "work"},
		{id: "r10", zone: "z3", type: "AAAA", name: "x.sub.example.org", content: "2001:db8::1"}
	]} | '"${1:-.}" > "$CLOUDFLARE"
	: > "$CLOUDFLARE.log"
}
left() { jq -r '[.records[].id] | join(" ")' "$CLOUDFLARE"; }
remove() { # <request id>
	sed -i '/^ddnsgo_/d' "$custom"; echo "ddnsgo_req $1" >> "$custom"
	sh "$dgm" service-event start ddnsgomerlinremove < /dev/null
}
two_entries() { # <provider of the second>
	local a b
	a=$(entry e1 "")
	b=$(entry e2 s3cret "$1" | jq '.ipv4.enable = false | .ipv4.domains = ["other.example.com"] | .ipv6 = {enable: true,
		gettype: "netInterface", domains: ["deep.sub.example.org", "中文.bücher.example.com", "c.example.com?comment=home%201",
		"x:sub.example.org", "a.example.com"]}')
	page_settings true true "$a" "$b"
}
ours="A a.example.com 192.0.2.1
AAAA a.example.com 2001:db8::1
AAAA c.example.com 2001:db8::1
AAAA deep.sub.example.org 2001:db8::1
AAAA x.sub.example.org 2001:db8::1
AAAA xn--fiq228c.xn--bcher-kva.example.com 2001:db8::1"

cloudflare_db
send m1 "$(two_entries cloudflare)"
check "records: exactly the ones ddns-go keeps" test "$(sh "$dgm" records < /dev/null | LC_ALL=C sort)" = "$ours"
check "records: listing deletes nothing" test "$(left)" = "r1 r2 r3 r4 r5 r6 r7 r8 r9 r10"
cloudflare_db '.deny = "r5"'
remove m2
check "remove, one refused: reported, ddns-go runs on and stays enabled" jq -e '.req == "m2" and .ok == false and .error == "removeFailed" and .running == true and .settings.merlin.enabled == true' "$state"
check "remove, one refused: the log gives the reason" grep -q 'Unauthorized to access requested resource' "$t/opt/var/log/ddns-go-merlin.log"
cloudflare_db '.ignorefilter = true'
remove m3
check "remove, records of other names in the answer: nothing deleted" bash -c "jq -e '.req == \"m3\" and .ok == false' '$state' && ! grep -q DELETE '$CLOUDFLARE.log'"
cloudflare_db '.token = "another"'
remove m4
check "remove, token refused: nothing deleted" bash -c "jq -e '.req == \"m4\" and .ok == false and .running == true' '$state' && ! grep -q DELETE '$CLOUDFLARE.log'"
cloudflare_db '.zones = {"example.com": "z1"}'
remove m5
check "remove, a domain's zone missing: nothing deleted" bash -c "jq -e '.req == \"m5\" and .ok == false' '$state' && ! grep -q DELETE '$CLOUDFLARE.log'"
cloudflare_db
send m6 "$(two_entries alidns)"
remove m7
check "remove, a provider it cannot do: nothing deleted" bash -c "jq -e '.req == \"m7\" and .ok == false and .running == true' '$state' && ! grep -q DELETE '$CLOUDFLARE.log'"
send m8 "$(two_entries cloudflare)"
cloudflare_db
remove m9
check "remove: every record of ours gone, every other left" test "$(left)" = "r3 r4 r6 r9"
check "remove: ddns-go stopped, switched off and saved, ddns-start put back" bash -c "jq -e '.req == \"m9\" and .ok == true and .running == false and .settings.merlin.enabled == false' '$state' && jq -e '.merlin.enabled == false and .ddns.dnsconf[1].dns.secret == \"s3cret\" and .ddns.dnsconf[0].ipv4.domains == [\"a.example.com\"]' '$settings' && grep -qx 'echo dummy' '$t/jffs/scripts/ddns-start'"
check "remove: settings still readable by the owner alone" test "$(stat -c %a "$settings")" = 600
check "remove: the token on no command line, nothing left in /tmp" bash -c "! grep -q s3cret '$CLOUDFLARE.log' && ! ls '$t'/tmp/ddns-go-merlin.want* '$t'/tmp/ddns-go-merlin.found*"
cloudflare_db
sh "$dgm" service-event start ddnsgomerlinremove < /dev/null
check "remove: the same request again does nothing" test ! -s "$CLOUDFLARE.log"

send r5 "$(page_settings true true "$(entry e1 "")")"
sh "$dgm" uninstall < /dev/null
check "uninstall: page, menu entry, hooks and process gone" bash -c "[ ! -e '$t/www/user/user2.asp' ] && [ ! -e '$t/www/user/ddns-go-merlin' ] && ! grep -q DDNSGo '$menu' && ! grep -q ddns-go-merlin '$t/jffs/scripts/service-event' && grep -qx 'echo dummy' '$t/jffs/scripts/ddns-start' && ! grep -q '^ddnsgo_' '$custom' && [ ! -e '$t/opt/var/run/ddns-go-merlin.pid' ]"
check "uninstall: settings kept for a later install" jq -e '.ddns.dnsconf[0].dns.secret == "s3cret"' "$settings"
check "uninstall: the other addon is as it was" bash -c "grep -qx other '$t/www/user/user1.asp' && grep -q 'other addon' '$t/jffs/scripts/service-event' && grep -qx 'skynet_x keep-me' '$custom'"

# The page's reader of ddns-go's own configuration files, with the js-yaml a build has downloaded.
# shellcheck source=/dev/null
. "$root/upstream.conf"
yaml=$root/.cache/js-yaml-$JS_YAML_VERSION.tgz
if [ -f "$yaml" ]; then tar -xzOf "$yaml" package/dist/browser/js-yaml.umd.min.js > "$t/js-yaml.js"
else echo "      $yaml is missing: run scripts/build-ipk.sh first"; fi
check "import: ddns-go's configuration files" node "$root/tests/import.js" "$t/js-yaml.js"

echo
[ "$fails" = 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
