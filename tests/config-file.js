// Reads the sample files in `tests/configs` with the page's `config-file.js`, and writes them again. Run by
// `tests/run.sh`, as `node tests/config-file.js <js-yaml.umd.min.js>`. The samples are written by hand after the
// `Config` struct of ddns-go 6.18.2 and, for `before-5.yaml`, its single configuration at the top level.
const assert = require("assert"), fs = require("fs"), path = require("path");
const yaml = require(path.resolve(process.argv[2]));
const { readDdnsGoConfig, writeDdnsGoConfig } = require("../files/opt/share/ddns-go-merlin/config-file.js");
const read = (f) => readDdnsGoConfig(fs.readFileSync(path.join(__dirname, "configs", f), "utf8"), yaml);

assert.deepStrictEqual(read("two.yaml"), { dnsconf: [
	{ name: "home",
		ipv4: { enable: true, gettype: "netInterface", url: "https://myip.ipip.net, https://ddns.oray.com/checkip",
			netinterface: "ens3", cmd: "", domains: ["a.example.com", "www:b.example.com"] },
		ipv6: { enable: true, gettype: "netInterface", url: "", netinterface: "ens3", cmd: "",
			domains: ["a.example.com"], ipv6reg: "@2" },
		dns: { name: "cloudflare", id: "", secret: 'tok: "1" #x', extparam: "" }, ttl: "600", httpinterface: "ens3" },
	{ name: "",
		ipv4: { enable: false, gettype: "url", url: "https://4.ipw.cn", netinterface: "", cmd: "", domains: [] },
		ipv6: { enable: true, gettype: "cmd", url: "", netinterface: "", cmd: "ip -6 addr show br0 | grep inet6",
			domains: ["c.example.com"], ipv6reg: "" },
		dns: { name: "alidns", id: "0123", secret: "s2", extparam: "" }, ttl: "", httpinterface: "" }],
	webhook: { webhookurl: "https://hook.example.com", webhookrequestbody: '{\n  "text": "#{ipv4Addr}"\n}',
		webhookheaders: "Authorization: Bearer x" } });

const old = read("before-5.yaml");
assert.strictEqual(old.dnsconf.length, 1);
assert.deepStrictEqual(old.dnsconf[0].dns, { name: "dnspod", id: "12345", secret: "abc", extparam: "" });
assert.deepStrictEqual(old.dnsconf[0].ipv4.domains, ["old.example.com"]);

// Writing: what is read back is the same, the page's own fields and a user are not in the file.
const two = read("two.yaml");
two.dnsconf[1].dns = { name: "alidns", id: "0123", secret: "0e1", extparam: "yes" };
const page = { dnsconf: two.dnsconf.map((c) => ({ ...c, merlinid: "m", hassecret: true })), webhook: two.webhook, lang: "en" };
const file = writeDdnsGoConfig(page, yaml);
assert.deepStrictEqual({ dnsconf: yaml.load(file).dnsconf, webhook: yaml.load(file).webhook }, two);
assert.deepStrictEqual(Object.keys(yaml.load(file)), ["dnsconf", "webhook", "notallowwanaccess", "lang"]);

const fails = (s) => { try { readDdnsGoConfig(s, yaml); } catch (e) { return e; } throw new Error("accepted: " + s); };
assert.strictEqual(fails("dnsconf:\n  - name: \"a\n").line > 0, true);
assert.strictEqual(fails("dnsconf: []").refused, true);
assert.throws(() => readDdnsGoConfig("a: 1", undefined), (e) => !e.refused);
for (const s of ["", "hello", "a: 1", "dnsconf: []", "- 1", "dnsconf: [null]"]) {
	assert.strictEqual(fails(s).line, undefined, s);
}
