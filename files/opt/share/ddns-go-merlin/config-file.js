// Reads and writes a configuration file of ddns-go's own (`.ddns_go_config.yaml`), from and to the entries the page
// edits. The page loads this file and js-yaml only when it imports or exports.
//
// readDdnsGoConfig(text, yaml) returns `{dnsconf: [...], webhook: {...}}`, or throws. An Error with
// `refused` is about the file: `line` is set when it is no valid YAML, and unset when it holds no
// ddns-go configuration. Any other error is a fault of the program.
// What belongs to ddns-go's own web page (its user, language and access limit) is left out, and a
// configuration has neither a `merlinid` nor `hassecret`: those are the page's.
//
// writeDdnsGoConfig(ddns, yaml) returns the file's text for `{dnsconf, webhook, lang}`. It names no user: ddns-go then
// takes the first user name and password entered on its web page, and lets nobody in from outside the local network.
(function (root) {
"use strict";

// Every scalar is read as the text it is written as: an ID such as `0123` must not become a number.
function text(v) { return typeof v === "string" && v !== "null" && v !== "~" ? v : ""; }
function flag(v) { return v === true || /^(true|yes|on|y)$/i.test(text(v)); }
function map(v) { return v && typeof v === "object" && !Array.isArray(v) ? v : {}; }
function address(v, v6) {
	v = map(v);
	var type = text(v.gettype);
	var out = { enable: flag(v.enable),
		gettype: /^(url|cmd|netInterface)$/.test(type) ? type : (text(v.url) ? "url" : "netInterface"),
		url: text(v.url), netinterface: text(v.netinterface), cmd: text(v.cmd),
		domains: (Array.isArray(v.domains) ? v.domains : []).map(function (d) { return text(d).trim(); }).filter(Boolean) };
	if (v6) { out.ipv6reg = text(v.ipv6reg); }
	return out;
}
function entry(c) {
	var dns = map(c.dns);
	return { name: text(c.name), ipv4: address(c.ipv4, false), ipv6: address(c.ipv6, true),
		dns: { name: text(dns.name), id: text(dns.id), secret: text(dns.secret), extparam: text(dns.extparam) },
		ttl: text(c.ttl), httpinterface: text(c.httpinterface) };
}

function refuse(line) {
	var e = new Error(line ? "not YAML" : "no configuration");
	e.refused = true;
	e.line = line;
	return e;
}

function readDdnsGoConfig(source, yaml) {
	var doc;
	try {
		doc = map(yaml.load(source.replace(/^﻿/, ""), { schema: yaml.FAILSAFE_SCHEMA }));
	} catch (e) {
		if (e.name !== "YAMLException") { throw e; }
		// js-yaml also throws on an empty file, without saying where.
		if (!e.mark) { throw refuse(); }
		throw refuse(e.mark.line + 1);
	}
	var list = Array.isArray(doc.dnsconf) ? doc.dnsconf : [];
	// Before 5.0 ddns-go kept a single configuration at the top level of the file.
	if (!list.length) { list = [doc]; }
	list = list.map(map).map(entry).filter(function (c) { return c.dns.name; });
	if (!list.length) { throw refuse(); }
	var hook = map(doc.webhook);
	return { dnsconf: list, webhook: { webhookurl: text(hook.webhookurl),
		webhookrequestbody: text(hook.webhookrequestbody), webhookheaders: text(hook.webhookheaders) } };
}

function writeDdnsGoConfig(ddns, yaml) {
	return yaml.dump({ dnsconf: ddns.dnsconf.map(entry), webhook: ddns.webhook, notallowwanaccess: true, lang: ddns.lang },
		{ lineWidth: -1 });
}

root.readDdnsGoConfig = readDdnsGoConfig;
root.writeDdnsGoConfig = writeDdnsGoConfig;
})(typeof window === "undefined" ? module.exports : window);
