<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge" />
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Expires" content="-1" />
<link rel="shortcut icon" href="images/favicon.png" />
<link rel="icon" href="images/favicon.png" />
<title>DDNS-Go</title>
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<style>
.dgm-hint { color: #FFCC00; font-size: 12px; margin-top: 4px; line-height: 1.5; }
.dgm-hint a, .dgm-desc a { color: #FFCC00; text-decoration: underline; }
.dgm-hint code, .dgm-notice code { background: rgba(255,255,255,.12); padding: 0 4px; border-radius: 3px; }
.dgm-chip { display: inline-block; padding: 2px 10px; border-radius: 10px; font-weight: bold;
	transition: background-color .25s ease, color .25s ease; }
.dgm-chip.on { background: #2f7d32; color: #fff; }
.dgm-chip.off { background: #6b7071; color: #fff; }
.dgm-chip.err { background: #b3261e; color: #fff; }
.dgm-notice { margin: 8px 5px; padding: 8px 12px; border-left: 4px solid #FFCC00; background: rgba(255,204,0,.10); }
.dgm-notice.err { border-left-color: #ff6b5e; background: rgba(255,107,94,.12); }
.dgm-notice.ok { border-left-color: #6fcf73; background: rgba(111,207,115,.12); }
.dgm-fold { overflow: hidden; transition: max-height .25s ease, opacity .25s ease; }
.dgm-fold.closed { max-height: 0 !important; opacity: 0; }
#dgm_conf { overflow: hidden; transition: height .25s ease; }
#dgm_conf.swap > div { animation: dgm-in .25s ease; }
@keyframes dgm-in { from { opacity: 0; } }
#dgm_conf .FormTable { margin-top: 12px; }
/* The firmware paints every span in a `FormTable` yellow on a dark ground. */
#dgm_conf .FormTable thead span { color: inherit; background: none; }
#dgm_conf_pick, #dgm_conf_name { width: 170px; box-sizing: border-box; vertical-align: middle; margin: 0 6px 0 0; }
#dgm_conf_row { display: flex; align-items: center; }
#dgm_conf_pick, #dgm_conf_name { flex: 1 1 0; min-width: 0; max-width: 170px; margin-right: 6px; }
#dgm_conf_row .dgm-small { flex: none; }
.dgm-io-row { padding-top: 8px; }
#dgm_io .dgm-io-row > span { display: inline-block; min-width: 46px; background: none; color: #fff; vertical-align: middle; }
#dgm_paste { display: block; height: 90px; margin: 8px 0; }
#dgm_paste::placeholder { color: #b9c7cb; }
#dgm_paste_box .dgm-small { margin-left: 0; }
.dgm-secret { position: relative; display: inline-block; width: 96%; }
.dgm-secret .dgm-wide { width: 100%; padding-right: 34px; }
.dgm-secret.plain .dgm-wide { padding-right: 4px; }
.dgm-secret.plain .dgm-eye { display: none; }
.dgm-eye { position: absolute; right: 2px; top: 50%; width: 30px; height: 24px; margin-top: -12px; padding: 3px 6px;
	border: 0; background: none; color: #fff; opacity: .75; cursor: pointer; transition: opacity .2s ease; }
.dgm-eye:hover, .dgm-eye:focus { opacity: 1; }
.dgm-eye:disabled { opacity: .3; cursor: default; }
.dgm-eye svg { display: block; width: 18px; height: 18px; fill: none; stroke: currentColor; stroke-width: 2;
	stroke-linecap: round; stroke-linejoin: round; }
.dgm-eye .slash { stroke-dasharray: 26; stroke-dashoffset: 0; transition: stroke-dashoffset .2s ease; }
.dgm-eye.on .slash { stroke-dashoffset: 26; }
.dgm-small { min-width: 0; margin-left: 6px; padding: 0 14px; vertical-align: middle; }
#dgm_conf .dgm-ip-body .FormTable { margin-top: -1px; }
.dgm-wide { width: 96%; box-sizing: border-box; }
textarea.dgm-wide { font-family: Lucida Console, Consolas, monospace; resize: vertical;
	background: #475a5f; color: #fff; border: 1px solid #222; padding: 4px; }
#dgm_log { width: 97%; height: 260px; overflow: auto; margin: 0; padding: 6px; background: #21282a;
	border: 1px solid #222; color: #d6e2e6; font: 12px/1.45 Lucida Console, Consolas, monospace;
	white-space: pre-wrap; word-break: break-all; }
.dgm-row-off { display: none; }
#dgm_ask { width: 480px; max-width: 90vw; box-sizing: border-box; padding: 18px 20px 16px; border: 1px solid #222;
	border-radius: 6px; background: #4D595D; color: #fff; font-size: 13px; box-shadow: 0 8px 30px rgba(0,0,0,.5);
	opacity: 0; transform: translateY(-8px); transition: opacity .25s ease, transform .25s cubic-bezier(.4,0,.2,1); }
#dgm_ask::backdrop { background: rgba(0,0,0,.55); opacity: 0; transition: opacity .25s ease; }
#dgm_ask.in, #dgm_ask.in::backdrop { opacity: 1; transform: none; }
#dgm_ask h3 { margin: 0 0 10px; font-size: 15px; }
#dgm_ask ul { max-height: 220px; overflow: auto; margin: 10px 0 16px; padding: 4px 10px; list-style: none; background: #21282a; }
#dgm_ask li { padding: 5px 0; font-weight: bold; word-break: break-all; }
#dgm_ask div { text-align: right; }
#dgm_ask .dgm-danger { background: #b3261e; }
@media (prefers-reduced-motion: reduce) {
	.dgm-fold, .dgm-chip, #dgm_conf, .dgm-eye, .dgm-eye .slash, #dgm_ask, #dgm_ask::backdrop { transition: none; }
	#dgm_conf.swap > div { animation: none; } }
</style>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" src="/user/ddns-go-merlin/providers.js"></script>
<script>
var custom_settings = <% get_custom_settings(); %>;
var router_lang = '<% nvram_get("preferred_lang"); %>';

(function () {
"use strict";

var BASE = "/user/ddns-go-merlin/";
var DRAFT_KEY = "ddns-go-merlin.draft";
var CHUNK = 2400;
var ZH = router_lang === "CN" || router_lang === "TW";
var PLANG = ZH ? "zh-cn" : "en";

var TEXT = {
	desc: ["公网 IP 变化时，自动更新域名解析", "Keeps your domain names pointed at this router's public address"],
	status: ["运行状态", "Status"],
	service: ["ddns-go", "ddns-go"],
	running: ["运行中", "Running"],
	stopped: ["未运行", "Stopped"],
	unknown: ["正在读取", "Loading"],
	version: ["版本", "Version"],
	updateNow: ["更新域名解析", "Update DNS"],
	removeDns: ["移除域名解析", "Remove DNS"],
	removeAsk: ["将关闭 ddns-go，并从 {p} 删除它为以下域名新建的解析", "This switches ddns-go off and deletes the records it created at {p} for"],
	removeYes: ["移除", "Remove"],
	cancel: ["取消", "Cancel"],
	removing: ["正在移除域名解析…", "Removing the DNS records…"],
	removed: ["域名解析已移除，ddns-go 已关闭", "DNS records removed. ddns-go is off"],
	removeFailed: ["移除失败，请查看日志", "Removing failed. See the log"],
	removeNot: ["暂不支持 {p}", "Not available for {p}"],
	general: ["基本设置", "General"],
	enable: ["启用 ddns-go", "Enable ddns-go"],
	interval: ["检查间隔（秒）", "Check interval (seconds)"],
	intervalHint: ["30–86400，IP 变化后才会更新解析", "30 to 86400. Records are updated only when the address changed"],
	fwDdns: ["同步到路由器自带的 DDNS", "Let the firmware's DDNS follow ddns-go"],
	fwDdnsHint: ["需在“外部网络(WAN) - DDNS”中将服务器设为 Custom，并填写主机名",
		"Under WAN - DDNS, choose Custom as the server and enter the host name"],
	fwNow: ["自带 DDNS 当前设置：", "Firmware's DDNS: "],
	fwOff: ["未启用", "off"],
	skipVerify: ["跳过 HTTPS 证书验证", "Skip HTTPS certificate verification"],
	dns: ["自定义 DNS 服务器", "Custom DNS server"],
	dnsHint: ["如 1.1.1.1，留空则使用系统 DNS", "For example 1.1.1.1. Leave empty to use the system's"],
	config: ["配置切换", "Configuration"],
	add: ["添加", "Add"],
	rename: ["重命名", "Rename"],
	remove: ["删除", "Delete"],
	io: ["导入与导出", "Import / Export"],
	ioTitle: ["导入或导出 ddns-go 的配置文件", "Import or export a configuration file of ddns-go"],
	importLabel: ["导入", "Import"],
	fromFile: ["选择文件", "Choose a file"],
	fromClipboard: ["从剪贴板", "From the clipboard"],
	pasteHere: ["在此处粘贴配置", "Paste the configuration here"],
	importPasted: ["导入", "Import"],
	exportLabel: ["导出", "Export"],
	toFile: ["保存为文件", "Save as a file"],
	toClipboard: ["复制到剪贴板", "Copy to the clipboard"],
	exporting: ["正在导出…", "Exporting…"],
	exported: ["配置已导出，其中包含密钥，请妥善保管", "Configuration exported. It holds your secrets, so keep it safe"],
	copied: ["配置已复制，其中包含密钥", "Configuration copied. It holds your secrets"],
	copyReady: ["配置已准备好", "The configuration is ready"],
	copy: ["复制", "Copy"],
	exportFailed: ["导出失败", "The export failed"],
	imported: ["已导入 {n} 份配置，应用后生效", "Configurations imported: {n}. Press Apply to use them"],
	replaced: ["已导入 {n} 份配置并替换原有配置，应用后生效",
		"Configurations imported: {n}, replacing the ones here. Press Apply to use them"],
	importIface: ["路由器无法通过网卡 {a} 获取 IP，已改用 {b}",
		"The router cannot get an address from {a}; {b} is used instead"],
	importEmpty: ["没有找到 ddns-go 的配置", "No ddns-go configuration found"],
	importBad: ["配置格式有误（第 {n} 行）", "Not valid YAML (line {n})"],
	importFailed: ["导入失败", "The import failed"],
	undo: ["撤销", "Undo"],
	dnsProvider: ["DNS 服务商", "DNS provider"],
	provider: ["服务商", "Provider"],
	secretKept: ["已保存，留空则不修改", "Saved; leave empty to keep it"],
	showSecret: ["显示", "Show"],
	hideSecret: ["隐藏", "Hide"],
	savedHidden: ["已保存的密钥无法查看", "A saved secret cannot be shown"],
	ttl: ["TTL", "TTL"],
	ttlHint: ["留空则自动设置", "Leave empty for automatic"],
	v4: ["IPv4", "IPv4"],
	v6: ["IPv6", "IPv6"],
	enabled: ["启用", "Enable"],
	getType: ["获取 IP 方式", "Get the address"],
	byIface: ["通过网卡获取", "From a network interface"],
	byUrl: ["通过接口获取", "From a web API"],
	byCmd: ["通过命令获取", "From a command"],
	iface: ["网卡", "Interface"],
	ifaceNone: ["没有可用的网卡", "No interface has a public address"],
	wan: ["WAN 口", "WAN"],
	url: ["接口地址", "API URLs"],
	urlHint: ["多个地址用英文逗号分隔，按顺序尝试", "Separate several with commas; they are tried in turn"],
	cmd: ["命令", "Command"],
	cmdHint: ["命令输出中需包含 IP 地址", "The command's output must contain the address"],
	domains: ["域名", "Domains"],
	domainsHint: ["每行一个。根域名识别有误时，用冒号隔开，如 <code>www:domain.example.com</code>",
		"One per line. If the root domain is recognized wrongly, set it off with a colon, e.g. <code>www:domain.example.com</code>"],
	reg: ["IPv6 匹配规则", "IPv6 address choice"],
	regHint: ["@1 为第一个地址，@2 为第二个，也可填正则表达式。留空则使用第一个",
		"@1 is the first address, @2 the second, or enter a regular expression. Empty means the first"],
	httpIf: ["HTTP 请求网卡", "Interface for requests"],
	httpIfHint: ["留空则使用默认网卡", "Leave empty for the default interface"],
	webhook: ["Webhook", "Webhook"],
	whUrl: ["URL", "URL"],
	whBody: ["RequestBody", "RequestBody"],
	whHeaders: ["Headers", "Headers"],
	whHint: ["更新成功或失败时发送通知。RequestBody 留空则使用 GET 请求<br />可用变量：#{ipv4Addr}、#{ipv4Result}、#{ipv4Domains}、#{ipv6Addr}、#{ipv6Result}、#{ipv6Domains}",
		"Called when an update succeeds or fails. An empty RequestBody sends a GET<br />Variables: #{ipv4Addr}, #{ipv4Result}, #{ipv4Domains}, #{ipv6Addr}, #{ipv6Result}, #{ipv6Domains}"],
	apply: ["应用本页面设置", "Apply"],
	log: ["日志", "Log"],
	clearLog: ["清空日志", "Clear log"],
	logEmpty: ["暂无日志", "No log yet"],
	saving: ["正在保存并重启 ddns-go…", "Saving and restarting ddns-go…"],
	saved: ["设置已保存", "Settings saved"],
	timeout: ["路由器没有响应。请通过 SSH 运行 <code>/opt/etc/init.d/S99ddns-go-merlin restart</code>，然后重试",
		"The router did not respond. Run <code>/opt/etc/init.d/S99ddns-go-merlin restart</code> over SSH and try again"],
	notSaved: ["保存失败，设置未更改", "Saving failed. Nothing was changed"],
	notStarted: ["设置已保存，但 ddns-go 启动失败，请查看日志", "Settings saved, but ddns-go did not start. See the log"],
	postFailed: ["请求失败：", "The request failed: "],
	dirty: ["有未应用的修改", "Changes not applied yet"],
	restored: ["已恢复未应用的修改，密钥需重新填写", "Unapplied changes were restored. Enter the secrets again"],
	discard: ["放弃修改", "Discard"],
	needDomain: ["请填写 {v} 域名", "Enter a domain for {v}"],
	needSecret: ["请填写 {f}", "Enter {f}"],
	needIp: ["请启用 IPv4 或 IPv6", "Enable IPv4 or IPv6"],
	noState: ["无法读取运行状态。请通过 SSH 运行 <code>/opt/etc/init.d/S99ddns-go-merlin restart</code>，然后刷新页面",
		"The status cannot be read. Run <code>/opt/etc/init.d/S99ddns-go-merlin restart</code> over SSH and reload the page"]
};
function t(key, vars) {
	var s = TEXT[key][ZH ? 0 : 1];
	if (vars) { for (var k in vars) { s = s.replace("{" + k + "}", vars[k]); } }
	return s;
}

var state = null;      // what the backend last reported
var model = null;      // the settings as edited on the page
var current = "";      // merlinid of the configuration shown
var shownKey = "";     // what the form was last drawn from
var dirty = false;
var busy = false;

// ---------------------------------------------------------------- small helpers

function $id(id) { return document.getElementById(id); }
function el(tag, attrs, children) {
	var node = document.createElement(tag);
	for (var k in (attrs || {})) {
		if (k === "html") { node.innerHTML = attrs[k]; }
		else if (k === "text") { node.textContent = attrs[k]; }
		else if (k.indexOf("on") === 0) { node.addEventListener(k.slice(2), attrs[k]); }
		else if (attrs[k] !== null && attrs[k] !== undefined) { node.setAttribute(k, attrs[k]); }
	}
	(children || []).forEach(function (c) { if (c) { node.appendChild(c); } });
	return node;
}
function clone(o) { return JSON.parse(JSON.stringify(o)); }
function newId() { return Date.now().toString(36) + Math.random().toString(36).slice(2, 8); }

// Opens or closes a block with a height transition instead of making it appear at once.
function fold(node, open, instant) {
	if (instant) {
		node.classList.toggle("closed", !open);
		node.style.maxHeight = open ? "none" : "0px";
		return;
	}
	if (open) {
		node.classList.remove("closed");
		node.style.maxHeight = node.scrollHeight + "px";
		setTimeout(function () { if (!node.classList.contains("closed")) { node.style.maxHeight = "none"; } }, 280);
	} else {
		node.style.maxHeight = node.scrollHeight + "px";
		void node.offsetHeight;
		node.classList.add("closed");
	}
}

function notice(kind, html, action) {
	var box = $id("dgm_notice");
	clearTimeout(notice.timer);
	box.className = "dgm-notice dgm-fold " + (kind || "");
	box.innerHTML = "";
	box.appendChild(el("span", { html: html }));
	if (action) {
		box.appendChild(document.createTextNode(" "));
		box.appendChild(el("a", { href: "#", text: action.label, style: "color:#FFCC00;text-decoration:underline",
			onclick: function (e) { e.preventDefault(); action.run(); } }));
	}
	fold(box, true);
	// The buttons are further down the page than the notice.
	if ((kind === "err" || action) && box.getBoundingClientRect().top < 0) {
		var still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
		box.scrollIntoView({ block: "center", behavior: still ? "auto" : "smooth" });
	}
}
function clearNotice() { fold($id("dgm_notice"), false); }

// ---------------------------------------------------------------- talking to the backend

function getState() {
	return fetch(BASE + "state.js?_=" + Date.now(), { credentials: "same-origin", cache: "no-store" })
		.then(function (r) { if (!r.ok) { throw new Error("HTTP " + r.status); } return r.text(); })
		.then(function (txt) { return JSON.parse(txt); });
}

function freshCustomSettings() {
	// Another addon may have changed the shared settings since this page loaded, and posting
	// replaces them all, so they are read again right before posting.
	return fetch(location.pathname + "?_=" + Date.now(), { credentials: "same-origin", cache: "no-store" })
		.then(function (r) { return r.text(); })
		.then(function (html) {
			var m = html.match(/var custom_settings = (\{.*\});/);
			return m ? JSON.parse(m[1]) : clone(custom_settings);
		})
		.catch(function () { return clone(custom_settings); });
}

function post(action, custom) {
	var page = location.pathname.replace(/^\//, "");
	var fields = { current_page: page, next_page: page, action_mode: "apply",
		action_script: "start_ddnsgomerlin" + action, action_wait: "1" };
	if (custom) { fields.amng_custom = JSON.stringify(custom); }
	var body = Object.keys(fields).map(function (k) {
		return encodeURIComponent(k) + "=" + encodeURIComponent(fields[k]);
	}).join("&");
	return fetch("/start_apply.htm", { method: "POST", credentials: "same-origin",
		headers: { "Content-Type": "application/x-www-form-urlencoded" }, body: body })
		.then(function (r) { if (!r.ok) { throw new Error("HTTP " + r.status); } });
}

function waitFor(test, seconds) {
	return new Promise(function (resolve, reject) {
		var left = seconds * 2;
		(function poll() {
			getState().then(function (s) {
				if (test(s)) { resolve(s); return; }
				throw new Error("not yet");
			}).catch(function () {
				left -= 1;
				if (left <= 0) { reject(new Error("timeout")); } else { setTimeout(poll, 500); }
			});
		})();
	});
}

function simpleAction(action) {
	if (busy) { return; }
	busy = true; setButtons();
	var before = state ? state.stamp : 0;
	post(action).then(function () {
		return waitFor(function (s) { return s.stamp > before; }, 30);
	}).then(function (s) { takeState(s); refreshLog(); })
	.catch(function (e) { notice("err", e.message === "timeout" ? t("timeout") : t("postFailed") + e.message); })
	.then(function () { busy = false; setButtons(); });
}

function b64url(text) {
	return btoa(unescape(encodeURIComponent(text))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function save() {
	if (busy) { return; }
	var problem = validate();
	if (problem) {
		if (problem.conf !== currentConf()) { showConf(problem.conf); }
		notice("err", problem.text);
		return;
	}
	busy = true; setButtons();
	notice("", t("saving"));
	var req = newId();
	var out = clone(model);
	out.ddns.dnsconf = filled();
	var data = b64url(JSON.stringify(out));
	freshCustomSettings().then(function (custom) {
		Object.keys(custom).forEach(function (k) { if (/^ddnsgo_/.test(k)) { delete custom[k]; } });
		custom.ddnsgo_req = req;
		for (var i = 0; i * CHUNK < data.length; i++) { custom["ddnsgo_d" + i] = data.substr(i * CHUNK, CHUNK); }
		return post("save", custom);
	}).then(function () {
		return waitFor(function (s) { return s.req === req; }, 30);
	}).then(function (s) {
		dirty = false;
		try { localStorage.removeItem(DRAFT_KEY); } catch (e) {}
		model = null;
		takeState(s);
		if (s.ok) { notice("ok", t("saved")); notice.timer = setTimeout(clearNotice, 4000); }
		else { notice("err", TEXT[s.error] ? t(s.error) : s.error); }
		refreshLog();
	}).catch(function (e) {
		notice("err", e.message === "timeout" ? t("timeout") : t("postFailed") + e.message);
	}).then(function () { busy = false; setButtons(); });
}

// ---------------------------------------------------------------- removing the DNS records

// The providers and the names of the domains in the saved settings, as `{providers, names}`. The backend works
// from the saved settings too, so edits not applied yet count for nothing here.
function savedRecords() {
	var out = { providers: [], names: [] };
	(state ? state.settings.ddns.dnsconf : []).forEach(function (c) {
		["ipv4", "ipv6"].forEach(function (f) {
			if (!c[f].enable) { return; }
			c[f].domains.forEach(function (d) {
				// `sub:root?option=...` names `sub.root`.
				var name = d.split("?")[0].trim().split(":").filter(Boolean).join(".");
				if (!name) { return; }
				if (out.providers.indexOf(c.dns.name) < 0) { out.providers.push(c.dns.name); }
				if (out.names.indexOf(name) < 0) { out.names.push(name); }
			});
		});
	});
	return out;
}
function providerNames(keys) {
	return keys.map(function (k) { return providerText((provider(k) || {}).name) || k; }).join(ZH ? "、" : ", ");
}
function notRemovable() {
	var can = (state && state.removable) || [];
	return savedRecords().providers.filter(function (p) { return can.indexOf(p) < 0; });
}

function closeAsk() {
	var box = $id("dgm_ask");
	if (!box.open || !box.classList.contains("in")) { return; }
	box.classList.remove("in");
	setTimeout(function () { box.close(); }, window.matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : 250);
}
function askRemove() {
	var box = $id("dgm_ask"), list = savedRecords();
	if (busy || box.open) { return; }
	$id("dgm_ask_text").textContent = t("removeAsk", { p: providerNames(list.providers) });
	var ul = $id("dgm_ask_list");
	ul.innerHTML = "";
	list.names.forEach(function (n) {
		ul.appendChild(el("li", { text: n }));
	});
	box.showModal();
	$id("dgm_ask_no").focus();
	void box.offsetHeight;
	box.classList.add("in");
}

function removeRecords() {
	closeAsk();
	if (busy) { return; }
	busy = true; setButtons();
	notice("", t("removing"));
	var req = newId();
	freshCustomSettings().then(function (custom) {
		Object.keys(custom).forEach(function (k) { if (/^ddnsgo_/.test(k)) { delete custom[k]; } });
		custom.ddnsgo_req = req;
		return post("remove", custom);
	}).then(function () {
		return waitFor(function (s) { return s.req === req; }, 180);
	}).then(function (s) {
		takeState(s);
		if (s.ok) {
			// Edits not applied yet stay on the page, but applying them must not start ddns-go again.
			if (dirty) { model.merlin.enabled = false; $id("dgm_enabled").checked = false; saveDraft(); }
			notice("ok", t("removed")); notice.timer = setTimeout(clearNotice, 4000);
		} else { notice("err", TEXT[s.error] ? t(s.error) : s.error); }
		refreshLog();
	}).catch(function (e) {
		notice("err", e.message === "timeout" ? t("timeout") : t("postFailed") + e.message);
	}).then(function () { busy = false; setButtons(); });
}

// ---------------------------------------------------------------- the draft kept in the browser

function saveDraft() {
	var copy = clone(model);
	copy.ddns.dnsconf.forEach(function (c) { if (c.dns.name !== "callback") { c.dns.secret = ""; } });
	try { localStorage.setItem(DRAFT_KEY, JSON.stringify(copy)); } catch (e) {}
}
function loadDraft() {
	try { return JSON.parse(localStorage.getItem(DRAFT_KEY) || "null"); } catch (e) { return null; }
}
function changed() {
	dirty = true;
	saveDraft();
	setButtons();
}
function discard() {
	try { localStorage.removeItem(DRAFT_KEY); } catch (e) {}
	dirty = false;
	model = clone(state.settings);
	renderForm();
	clearNotice();
	setButtons();
}

// ---------------------------------------------------------------- the form

function provider(name) {
	return (typeof DNS_PROVIDERS !== "undefined" && DNS_PROVIDERS[name]) || null;
}
function providerText(obj) { return obj ? (obj[PLANG] || obj.en || "") : ""; }

function newEntry() {
	var wan = state.wan_if || "";
	var v6 = "";
	(state.interfaces || []).forEach(function (i) {
		if (i.ipv6.length && (!v6 || i.name === wan)) { v6 = i.name; }
	});
	return { merlinid: newId(), name: "",
		ipv4: { enable: true, gettype: "netInterface", url: "https://myip.ipip.net, https://ddns.oray.com/checkip, https://ip.3322.net, https://4.ipw.cn",
			netinterface: wan, cmd: "", domains: [] },
		ipv6: { enable: false, gettype: "netInterface", url: "https://speed.neu6.edu.cn/getIP.php, https://v6.ident.me, https://6.ipw.cn",
			netinterface: v6, cmd: "", domains: [], ipv6reg: "" },
		dns: { name: "cloudflare", id: "", secret: "", extparam: "" }, ttl: "", httpinterface: "", hassecret: false };
}

function row(label, control, hint, extra) {
	var td = el("td", {}, [control]);
	if (hint) { td.appendChild(el("div", { "class": "dgm-hint", html: hint })); }
	var tr = el("tr", extra || {}, [el("th", { text: label, width: "30%" }), td]);
	tr._label = tr.firstChild; tr._hint = td.lastChild;
	return tr;
}
function textInput(value, onchange, attrs) {
	var a = { type: "text", "class": "input_32_table", autocomplete: "off", autocorrect: "off", autocapitalize: "off" };
	for (var k in (attrs || {})) { a[k] = attrs[k]; }
	var input = el("input", a);
	input.value = value || "";
	input.addEventListener("input", function () { onchange(input.value); changed(); });
	return input;
}
function checkbox(value, onchange) {
	var input = el("input", { type: "checkbox" });
	input.checked = !!value;
	input.addEventListener("change", function () { onchange(input.checked); changed(); });
	return input;
}
function select(options, value, onchange) {
	var s = el("select", { "class": "input_option" });
	options.forEach(function (o) { s.appendChild(el("option", { value: o[0], text: o[1] })); });
	s.value = value;
	if (s.value !== value && value) { s.appendChild(el("option", { value: value, text: value })); s.value = value; }
	s.addEventListener("change", function () { onchange(s.value); changed(); });
	return s;
}
function show(tr, visible) { tr.classList.toggle("dgm-row-off", !visible); }

function ifaceOptions(family) {
	var out = [];
	(state.interfaces || []).forEach(function (i) {
		var addrs = i[family];
		if (!addrs.length) { return; }
		var tag = i.name === state.wan_if ? "  [" + t("wan") + "]" : "";
		out.push([i.name, i.name + tag + "  " + addrs[0] + (addrs.length > 1 ? " (+" + (addrs.length - 1) + ")" : "")]);
	});
	if (!out.length) { out.push(["", t("ifaceNone")]); }
	return out;
}

function formTable(head, rows) {
	return el("table", { width: "100%", border: "1", align: "center", cellpadding: "4", cellspacing: "0",
		bordercolor: "#6b8fa3", "class": "FormTable" }, [
		head && el("thead", {}, [el("tr", {}, [el("td", { colspan: "2" }, head)])]),
		el("tbody", {}, rows)
	]);
}

// IPv4 and IPv6 are sections of their own: the title and the switch always show,
// the rest opens with the switch.
function ipSection(conf, key) {
	var v6 = key === "ipv6";
	var c = conf[key];
	var rows = [];
	var typeSel, ifaceRow, urlRow, cmdRow, regRow, domRow, typeRow;
	function sync() {
		show(ifaceRow, c.gettype === "netInterface");
		show(urlRow, c.gettype === "url");
		show(cmdRow, c.gettype === "cmd");
		if (regRow) { show(regRow, c.gettype === "netInterface"); }
	}
	typeSel = select([["netInterface", t("byIface")], ["url", t("byUrl")], ["cmd", t("byCmd")]], c.gettype,
		function (v) { c.gettype = v; sync(); });
	typeRow = row(t("getType"), typeSel);
	if (c.gettype === "netInterface" && !c.netinterface) { c.netinterface = ifaceOptions(key)[0][0]; }
	ifaceRow = row(t("iface"), select(ifaceOptions(key), c.netinterface, function (v) { c.netinterface = v; }));
	urlRow = row(t("url"), textInput(c.url, function (v) { c.url = v; }, { "class": "input_32_table dgm-wide" }), t("urlHint"));
	cmdRow = row(t("cmd"), textInput(c.cmd, function (v) { c.cmd = v; }, { "class": "input_32_table dgm-wide" }), t("cmdHint"));
	rows.push(typeRow, ifaceRow, urlRow, cmdRow);
	if (v6) {
		regRow = row(t("reg"), textInput(c.ipv6reg, function (v) { c.ipv6reg = v.trim(); }), t("regHint"));
		rows.push(regRow);
	}
	var area = el("textarea", { "class": "dgm-wide", rows: "3", spellcheck: "false" });
	area.value = (c.domains || []).join("\n");
	area.addEventListener("input", function () {
		c.domains = area.value.split(/\r?\n/).map(function (d) { return d.trim(); }).filter(Boolean);
		changed();
	});
	domRow = row(t("domains"), area, t("domainsHint"));
	rows.push(domRow);
	sync();
	var body = el("div", { "class": "dgm-ip-body dgm-fold" }, [formTable(null, rows)]);
	fold(body, c.enable, true);
	var title = el("span", { text: t(v6 ? "v6" : "v4") });
	var enableRow = row(t("enabled"), checkbox(c.enable, function (v) { c.enable = v; fold(body, v); }));
	return el("div", {}, [formTable([title], [enableRow]), body]);
}

function confSections(conf) {
	var idRow, secretRow, extRow, secretInput, secretBox, eye, helpBox;
	var shown = false;

	// The eye shows what is in the field. A saved secret is not: the router never sends it back.
	function syncEye() {
		var plain = conf.dns.name === "callback", saved = !plain && conf.hassecret && !conf.dns.secret;
		if (saved) { shown = false; }
		secretInput.type = plain || shown ? "text" : "password";
		secretBox.classList.toggle("plain", plain);
		eye.classList.toggle("on", shown);
		eye.disabled = saved;
		eye.title = t(saved ? "savedHidden" : shown ? "hideSecret" : "showSecret");
		eye.setAttribute("aria-label", eye.title);
	}

	function syncProvider() {
		var p = provider(conf.dns.name) || {};
		show(idRow, !!p.idLabel);
		idRow._label.textContent = p.idLabel || "ID";
		secretRow._label.textContent = p.secretLabel || "Secret";
		show(extRow, !!p.extParamLabel);
		extRow._label.textContent = p.extParamLabel || "";
		if (extRow._hint) { extRow._hint.innerHTML = providerText(p.extParamHelpHtml); }
		helpBox.innerHTML = providerText(p.helpHtml);
		var plain = conf.dns.name === "callback";
		secretInput.placeholder = (!plain && conf.hassecret) ? t("secretKept") : "";
		shown = false;
		syncEye();
	}

	var names = Object.keys(typeof DNS_PROVIDERS !== "undefined" ? DNS_PROVIDERS : {}).map(function (k) {
		return [k, providerText(DNS_PROVIDERS[k].name) || k];
	});
	var providerSel = select(names, conf.dns.name, function (v) {
		// A new id, so that the backend does not keep the secret of the provider chosen before.
		if (v !== conf.dns.name) { conf.hassecret = false; conf.merlinid = current = newId(); }
		conf.dns.name = v; syncProvider(); renderPicker();
	});
	helpBox = el("div", { "class": "dgm-hint" });
	var providerRow = el("tr", {}, [el("th", { text: t("provider"), width: "30%" }), el("td", {}, [providerSel, helpBox])]);
	idRow = row("ID", textInput(conf.dns.id, function (v) { conf.dns.id = v.trim(); }, { "class": "input_32_table dgm-wide" }));
	secretInput = textInput(conf.dns.secret, function (v) { conf.dns.secret = v.trim(); syncEye(); },
		{ type: "password", "class": "input_32_table dgm-wide", autocomplete: "new-password" });
	eye = el("button", { type: "button", "class": "dgm-eye", onclick: function () { shown = !shown; syncEye(); },
		html: '<svg viewBox="0 0 24 24"><path d="M1.5 12S5 5 12 5s10.5 7 10.5 7S19 19 12 19 1.5 12 1.5 12z"/>' +
			'<circle cx="12" cy="12" r="3"/><path class="slash" d="M3 3l18 18"/></svg>' });
	secretBox = el("div", { "class": "dgm-secret" }, [secretInput, eye]);
	secretRow = row("Secret", secretBox);
	extRow = row("", textInput(conf.dns.extparam, function (v) { conf.dns.extparam = v.trim(); }), " ");

	var rows = [
		providerRow, idRow, secretRow, extRow,
		row(t("ttl"), textInput(conf.ttl, function (v) { conf.ttl = v.trim(); }, { "class": "input_6_table" }), t("ttlHint")),
		row(t("httpIf"), textInput(conf.httpinterface, function (v) { conf.httpinterface = v.trim(); },
			{ "class": "input_15_table" }), t("httpIfHint"))
	];
	syncProvider();

	return el("div", {}, [
		formTable([el("span", { text: t("dnsProvider") })], rows), ipSection(conf, "ipv4"), ipSection(conf, "ipv6")]);
}

// ---------------------------------------------------------------- the configurations, one shown at a time

function currentConf() {
	var list = model.ddns.dnsconf;
	return list.filter(function (c) { return c.merlinid === current; })[0] || list[0];
}
function confLabel(conf) {
	return conf.name || (model.ddns.dnsconf.indexOf(conf) + 1) + " - " +
		(providerText((provider(conf.dns.name) || {}).name) || conf.dns.name);
}
// As it was added, with nothing entered.
function isBlank(conf) {
	var fresh = newEntry();
	fresh.merlinid = conf.merlinid;
	return JSON.stringify(fresh) === JSON.stringify(conf);
}
function filled() { return model.ddns.dnsconf.filter(function (c) { return !isBlank(c); }); }

function renderPicker() {
	var pick = $id("dgm_conf_pick");
	pick.innerHTML = "";
	model.ddns.dnsconf.forEach(function (c) { pick.appendChild(el("option", { value: c.merlinid, text: confLabel(c) })); });
	pick.value = currentConf().merlinid;
}

function renderConf() {
	// There is always one to fill in.
	if (!model.ddns.dnsconf.length) { model.ddns.dnsconf.push(newEntry()); }
	var conf = currentConf();
	current = conf.merlinid;
	endRename();
	var box = $id("dgm_conf");
	box.innerHTML = "";
	box.appendChild(confSections(conf));
	renderPicker();
}

function showConf(conf) {
	var box = $id("dgm_conf"), from = box.offsetHeight;
	current = conf ? conf.merlinid : "";
	renderConf();
	var to = box.offsetHeight;
	box.classList.remove("swap");
	box.style.height = from + "px";
	void box.offsetHeight;
	box.classList.add("swap");
	box.style.height = to + "px";
	clearTimeout(showConf.timer);
	showConf.timer = setTimeout(function () { box.style.height = ""; box.classList.remove("swap"); }, 280);
}

function addConf() {
	var conf = newEntry();
	model.ddns.dnsconf.push(conf);
	showConf(conf);
}

function removeConf() {
	var list = model.ddns.dnsconf, conf = currentConf(), i = list.indexOf(conf);
	if (!isBlank(conf)) { list.splice(i, 1); changed(); } else { list.splice(i, 1); }
	showConf(list[Math.max(i - 1, 0)]);
}

function loadScript(name) {
	return new Promise(function (resolve, reject) {
		document.head.appendChild(el("script", { src: BASE + name, onload: resolve, onerror: reject }));
	});
}
function escapeHtml(s) { return el("i", { text: s }).innerHTML; }

// The file may come from another machine: an interface the router does not have, or that has no
// address there, is replaced by the one a new configuration would use. Returns the replacements that matter, as
// `{a, b}`.
function fitInterfaces(conf) {
	var swaps = [], fresh = newEntry();
	["ipv4", "ipv6"].forEach(function (key) {
		var c = conf[key], used = c.enable && c.gettype === "netInterface";
		var known = (state.interfaces || []).some(function (i) { return i.name === c.netinterface && i[key].length; });
		if (known) { return; }
		if (used && c.netinterface && fresh[key].netinterface) { swaps.push({ a: c.netinterface, b: fresh[key].netinterface }); }
		c.netinterface = fresh[key].netinterface;
		if (key === "ipv6") { c.ipv6reg = ""; }
	});
	if (!(state.interfaces || []).some(function (i) { return i.name === conf.httpinterface; })) { conf.httpinterface = ""; }
	return swaps;
}

function loadYaml() {
	return window.jsyaml && window.readDdnsGoConfig ? Promise.resolve()
		: Promise.all([loadScript("js-yaml.js"), loadScript("config-file.js")]);
}

// Puts the configurations and webhook of a configuration file in the place of those on the page.
// Nothing is saved until Apply, and Undo brings the page back to what it was.
function importText(source) { // <the file's text, or a promise of it>
	Promise.all([source, loadYaml()]).then(function (r) {
		var got;
		try { got = window.readDdnsGoConfig(r[0], window.jsyaml); }
		catch (e) {
			if (!e.refused) { throw e; }
			notice("err", e.line ? t("importBad", { n: e.line }) : t("importEmpty"));
			return;
		}
		var before = model, wasDirty = dirty, shown = current, seen = {};
		var lines = [t(filled().length ? "replaced" : "imported", { n: got.dnsconf.length })];
		model = clone(model);
		got.dnsconf.forEach(function (c) {
			c.merlinid = newId();
			c.hassecret = false;
			fitInterfaces(c).forEach(function (s) {
				var line = t("importIface", { a: escapeHtml(s.a), b: escapeHtml(s.b) });
				if (!seen[line]) { seen[line] = true; lines.push(line); }
			});
		});
		model.ddns.dnsconf = got.dnsconf;
		model.ddns.webhook = got.webhook;
		current = "";
		changed();
		renderForm();
		showConf(currentConf());
		openIo(false);
		notice("", lines.join("<br />"), { label: t("undo"), run: function () {
			current = shown;
			if (!wasDirty) { discard(); return; }
			model = before;
			renderForm();
			changed();
			clearNotice();
		} });
	}).catch(function (e) { console.error(e); notice("err", t("importFailed")); });
}

function openIo(open) {
	var box = $id("dgm_io");
	if (open === !box.classList.contains("closed")) { return; }
	if (open) { fold($id("dgm_paste_box"), false, true); }
	setPasted("");
	fold(box, open);
}
function setPasted(text) {
	$id("dgm_paste").value = text;
	$id("dgm_paste_go").disabled = !text.trim();
}
// Opens the field to paste into, filled already where the browser lets the page read the clipboard: not over HTTP.
function openPaste() {
	fold($id("dgm_paste_box"), true);
	$id("dgm_paste").focus();
	if (navigator.clipboard && navigator.clipboard.readText) {
		navigator.clipboard.readText().then(function (s) { if (!$id("dgm_paste").value) { setPasted(s); } }, function () {});
	}
}

// The saved secrets, `{<merlinid>: <secret>}`. The router puts them for a minute into a file named after a key made
// here.
function getSecrets() {
	var key = "", bytes = crypto.getRandomValues(new Uint8Array(16));
	for (var i = 0; i < bytes.length; i++) { key += (bytes[i] + 256).toString(16).slice(1); }
	return freshCustomSettings().then(function (custom) {
		Object.keys(custom).forEach(function (k) { if (/^ddnsgo_/.test(k)) { delete custom[k]; } });
		custom.ddnsgo_key = key;
		return post("export", custom);
	}).then(function () {
		var left = 60;
		return new Promise(function (resolve, reject) {
			(function poll() {
				fetch(BASE + "secrets-" + key + ".js?_=" + Date.now(), { credentials: "same-origin", cache: "no-store" })
					.then(function (r) { if (!r.ok) { throw new Error("not yet"); } return r.text(); })
					.then(function (txt) { resolve(JSON.parse(txt)); })
					.catch(function () {
						left -= 1;
						if (left <= 0) { reject(new Error("timeout")); } else { setTimeout(poll, 300); }
					});
			})();
		});
	});
}

// Gives the text of a configuration file with what the page shows, edits not applied yet included.
function exportText() {
	var list = clone(filled());
	var saved = list.some(function (c) { return c.hassecret && !c.dns.secret; });
	return Promise.all([saved ? getSecrets() : {}, loadYaml()]).then(function (r) {
		list.forEach(function (c) {
			if (!c.hassecret || c.dns.secret) { return; }
			if (!r[0][c.merlinid]) { throw new Error("no secret for " + confLabel(c)); }
			c.dns.secret = r[0][c.merlinid];
		});
		return window.writeDdnsGoConfig({ dnsconf: list, webhook: clone(model.ddns.webhook), lang: model.ddns.lang }, window.jsyaml);
	});
}
function runExport(use) {
	if (busy) { return; }
	busy = true; setButtons();
	notice("", t("exporting"));
	exportText().then(use).catch(function (e) {
		console.error(e);
		notice("err", e.message === "timeout" ? t("timeout") : t("exportFailed"));
	}).then(function () { busy = false; setButtons(); });
}
function exportFile() {
	runExport(function (text) {
		var url = URL.createObjectURL(new Blob([text], { type: "application/yaml" }));
		var a = el("a", { href: url, download: "ddns_go_config.yaml" });
		document.body.appendChild(a);
		a.click();
		a.remove();
		setTimeout(function () { URL.revokeObjectURL(url); }, 10000);
		openIo(false);
		notice("ok", t("exported"));
	});
}
// Copying what is selected in a field: the only way over HTTP, and where the browser refuses the other one.
function copySelected(text) {
	var area = el("textarea", { readonly: "readonly", style: "position:fixed;top:0;left:0;opacity:0" });
	area.value = text;
	document.body.appendChild(area);
	area.select();
	var ok = false;
	try { ok = document.execCommand("copy"); } catch (e) {}
	area.remove();
	return ok;
}
function copyText(text) { // resolves to whether it was copied
	if (!navigator.clipboard || !navigator.clipboard.writeText) { return Promise.resolve(copySelected(text)); }
	return navigator.clipboard.writeText(text).then(function () { return true; }, function () { return copySelected(text); });
}
function exportClipboard() {
	runExport(function copy(text) {
		return copyText(text).then(function (ok) {
			if (ok) { openIo(false); notice("ok", t("copied")); return; }
			// The browser copies only right after a click, and the router's answer may take longer than that.
			notice("", t("copyReady"), { label: t("copy"), run: function () { copy(text); } });
		});
	});
}

// The name is edited in the place of the list: Enter or leaving the field keeps it, Escape does not.
function startRename() {
	var input = $id("dgm_conf_name"), conf = currentConf();
	input.value = conf.name;
	conf.name = "";
	input.placeholder = confLabel(conf);
	conf.name = input.value;
	$id("dgm_conf_pick").style.display = "none";
	input.style.display = "";
	input.focus();
	input.select();
}
function endRename(keep) {
	var input = $id("dgm_conf_name"), conf = currentConf(), name = input.value.trim();
	if (input.style.display === "none") { return; }
	input.style.display = "none";
	$id("dgm_conf_pick").style.display = "";
	if (keep && name !== conf.name) { conf.name = name; renderPicker(); changed(); }
}

function bindGeneral(id, get, set, kind) {
	var input = $id(id);
	if (kind === "check") { input.checked = !!get(); } else { input.value = get(); }
	input.oninput = input.onchange = function () {
		set(kind === "check" ? input.checked : input.value);
		changed();
	};
}

function renderForm() {
	var m = model.merlin, w = model.ddns.webhook;
	model.ddns.lang = ZH ? "zh" : "en";
	bindGeneral("dgm_enabled", function () { return m.enabled; }, function (v) { m.enabled = v; }, "check");
	bindGeneral("dgm_interval", function () { return m.interval; }, function (v) { m.interval = parseInt(v, 10) || 300; });
	bindGeneral("dgm_fwddns", function () { return m.firmware_ddns; }, function (v) { m.firmware_ddns = v; }, "check");
	bindGeneral("dgm_skipverify", function () { return m.skipverify; }, function (v) { m.skipverify = v; }, "check");
	bindGeneral("dgm_dns", function () { return m.dns; }, function (v) { m.dns = v.trim(); });
	bindGeneral("dgm_wh_url", function () { return w.webhookurl; }, function (v) { w.webhookurl = v.trim(); });
	bindGeneral("dgm_wh_body", function () { return w.webhookrequestbody; }, function (v) { w.webhookrequestbody = v; });
	bindGeneral("dgm_wh_headers", function () { return w.webhookheaders; }, function (v) { w.webhookheaders = v; });
	renderConf();
}

// The first thing missing, as `{conf, text}`, or `null`. A configuration never filled in is no mistake,
// unless ddns-go is to run and there is no other.
function validate() {
	var list = filled();
	if (!list.length && model.merlin.enabled) { list = [currentConf()]; }
	for (var i = 0; i < list.length; i++) {
		var c = list[i], p = provider(c.dns.name) || {}, text = "";
		if (p.idLabel && !c.dns.id) { text = t("needSecret", { f: p.idLabel }); }
		else if (c.dns.name !== "callback" && !c.dns.secret && !c.hassecret) {
			text = t("needSecret", { f: p.secretLabel || "Secret" });
		}
		else if (!c.ipv4.enable && !c.ipv6.enable) { text = t("needIp"); }
		else if (c.ipv4.enable && !c.ipv4.domains.length) { text = t("needDomain", { v: "IPv4" }); }
		else if (c.ipv6.enable && !c.ipv6.domains.length) { text = t("needDomain", { v: "IPv6" }); }
		if (text) { return { conf: c, text: text }; }
	}
	return null;
}

// ---------------------------------------------------------------- status and log

function setButtons() {
	$id("dgm_apply").disabled = busy;
	$id("dgm_update").disabled = busy || !(state && state.running);
	var cannot = notRemovable();
	$id("dgm_remove").disabled = busy || cannot.length > 0 || !savedRecords().names.length;
	$id("dgm_remove").title = cannot.length ? t("removeNot", { p: providerNames(cannot) }) : "";
	$id("dgm_clear").disabled = busy;
	$id("dgm_export_file").disabled = $id("dgm_export_clip").disabled = busy || !model || !filled().length;
	$id("dgm_dirty").style.visibility = dirty ? "visible" : "hidden";
}

function renderStatus() {
	var chip = $id("dgm_chip");
	chip.className = "dgm-chip " + (state.running ? "on" : "off");
	chip.textContent = state.running ? t("running") : t("stopped");
	$id("dgm_version").textContent = "ddns-go " + (state.ddns_go_version || "?") + "    ddns-go-merlin " + state.version;
	var fw = state.firmware || {};
	$id("dgm_fwnow").textContent = t("fwNow") + (fw.enable === "1"
		? (fw.server || "?") + (fw.hostname ? "  " + fw.hostname : "") : t("fwOff"));
}

function takeState(s) {
	state = s;
	renderStatus();
	// Drawn again only when something changed, so that an open list or a name being typed stays.
	var key = JSON.stringify([s.settings, s.interfaces, s.wan_if]);
	if (!model || (!dirty && key !== shownKey)) {
		model = clone(s.settings);
		renderForm();
	}
	shownKey = key;
	setButtons();
}

function localTime(line) {
	// ddns-go writes UTC where the system has no zone database; show the reader's own time.
	var m = line.match(/^(\d{4})\/(\d\d)\/(\d\d) (\d\d):(\d\d):(\d\d) /);
	if (!m || !state || !state.log_utc) { return line; }
	var d = new Date(Date.UTC(+m[1], +m[2] - 1, +m[3], +m[4], +m[5], +m[6]));
	function p(n) { return (n < 10 ? "0" : "") + n; }
	return d.getFullYear() + "/" + p(d.getMonth() + 1) + "/" + p(d.getDate()) + " " + p(d.getHours()) + ":" +
		p(d.getMinutes()) + ":" + p(d.getSeconds()) + " " + line.slice(m[0].length);
}

var lastLog = null;
function refreshLog() {
	return fetch(BASE + "log.js?_=" + Date.now(), { credentials: "same-origin", cache: "no-store" })
		.then(function (r) { return r.ok ? r.text() : ""; })
		.then(function (txt) {
			if (txt === lastLog) { return; }
			lastLog = txt;
			var box = $id("dgm_log");
			// Follow the end only while the reader is already there.
			var atEnd = box.scrollHeight - box.scrollTop - box.clientHeight < 30;
			box.textContent = txt ? txt.split("\n").map(localTime).join("\n") : t("logEmpty");
			if (atEnd) { box.scrollTop = box.scrollHeight; }
		}).catch(function () {});
}

// ---------------------------------------------------------------- start

function fillTexts() {
	var nodes = document.querySelectorAll("[data-t]");
	for (var i = 0; i < nodes.length; i++) {
		var key = nodes[i].getAttribute("data-t");
		if (nodes[i].tagName === "INPUT") { nodes[i].value = t(key); } else { nodes[i].innerHTML = t(key); }
	}
}

window.dgmInitial = function () {
	show_menu();
	fillTexts();
	$id("dgm_apply").onclick = save;
	$id("dgm_update").onclick = function () { simpleAction("restart"); };
	$id("dgm_remove").onclick = askRemove;
	$id("dgm_ask_no").onclick = closeAsk;
	$id("dgm_ask_yes").onclick = removeRecords;
	$id("dgm_ask").oncancel = function (e) { e.preventDefault(); closeAsk(); };
	$id("dgm_clear").onclick = function () { lastLog = null; simpleAction("clearlog"); };
	$id("dgm_conf_add").onclick = addConf;
	$id("dgm_conf_rename").onclick = startRename;
	$id("dgm_conf_remove").onclick = removeConf;
	$id("dgm_conf_io").title = t("ioTitle");
	$id("dgm_conf_io").onclick = function () { openIo($id("dgm_io").classList.contains("closed")); };
	$id("dgm_import_file").onclick = function () { $id("dgm_conf_file").click(); };
	$id("dgm_import_clip").onclick = openPaste;
	$id("dgm_export_file").onclick = exportFile;
	$id("dgm_export_clip").onclick = exportClipboard;
	$id("dgm_paste").placeholder = t("pasteHere");
	$id("dgm_paste").oninput = function () { $id("dgm_paste_go").disabled = !this.value.trim(); };
	$id("dgm_paste_go").onclick = function () { importText($id("dgm_paste").value); };
	$id("dgm_conf_file").onchange = function () {
		if (this.files[0]) { importText(this.files[0].text()); }
		this.value = "";
	};
	$id("dgm_conf_pick").onchange = function () {
		var id = this.value;
		showConf(model.ddns.dnsconf.filter(function (c) { return c.merlinid === id; })[0]);
	};
	$id("dgm_conf_name").onblur = function () { endRename(true); };
	$id("dgm_conf_name").onkeydown = function (e) {
		if (e.key === "Enter") { e.preventDefault(); endRename(true); }
		if (e.key === "Escape") { endRename(false); }
	};
	getState().then(function (s) {
		var draft = loadDraft();
		state = s;
		if (draft && draft.ddns && draft.merlin) {
			// Secrets never go into the draft: an entry still on the router keeps its saved one.
			draft.ddns.dnsconf.forEach(function (c) {
				var saved = s.settings.ddns.dnsconf.filter(function (o) { return o.merlinid === c.merlinid; })[0];
				c.hassecret = !!(saved && saved.hassecret);
			});
			model = draft;
			dirty = true;
			notice("", t("restored"), { label: t("discard"), run: discard });
		}
		takeState(s);
		if (dirty) { renderForm(); }
		refreshLog().then(function () { var b = $id("dgm_log"); b.scrollTop = b.scrollHeight; });
		setInterval(function () {
			if (document.hidden || busy) { return; }
			getState().then(function (n) { if (!busy) { takeState(n); } }).catch(function () {});
			refreshLog();
		}, 5000);
	}).catch(function () {
		notice("err", t("noState"));
	});
};
})();
</script>
</head>
<body onload="dgmInitial();" class="bg">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>
<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="form" action="/start_apply.htm" target="hidden_frame" onsubmit="return false;">
<input type="hidden" name="current_page" value="" />
<input type="hidden" name="next_page" value="" />
<input type="hidden" name="group_id" value="" />
<input type="hidden" name="modified" value="0" />
<input type="hidden" name="action_mode" value="apply" />
<input type="hidden" name="action_wait" value="1" />
<input type="hidden" name="first_time" value="" />
<input type="hidden" name="action_script" value="" />
<input type="hidden" name="preferred_lang" id="preferred_lang" value="<% nvram_get("preferred_lang"); %>" />
<input type="hidden" name="firmver" value="<% nvram_get("firmver"); %>" />
<input type="hidden" name="amng_custom" id="amng_custom" value="" />
<table class="content" align="center" cellpadding="0" cellspacing="0">
<tr>
<td width="17">&nbsp;</td>
<td valign="top" width="202">
<div id="mainMenu"></div>
<div id="subMenu"></div>
</td>
<td valign="top">
<div id="tabMenu" class="submenuBlock"></div>
<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
<tr>
<td align="left" valign="top">
<table width="760px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle">
<tr>
<td bgcolor="#4D595D" colspan="3" valign="top">
<div>&nbsp;</div>
<div class="formfonttitle">DDNS-Go</div>
<div style="margin:10px 0 10px 5px;" class="splitLine"></div>
<div class="formfontdesc dgm-desc" data-t="desc"></div>
<div id="dgm_notice" class="dgm-notice dgm-fold closed" style="max-height:0"></div>

<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
<thead><tr><td colspan="2" data-t="status"></td></tr></thead>
<tr>
<th width="30%" data-t="service"></th>
<td>
<span id="dgm_chip" class="dgm-chip off" data-t="unknown"></span>
<input type="button" id="dgm_update" class="button_gen" style="margin-left:14px" data-t="updateNow" value="" disabled="disabled" />
<input type="button" id="dgm_remove" class="button_gen" style="margin-left:6px" data-t="removeDns" value="" disabled="disabled" />
</td>
</tr>
<tr>
<th data-t="version"></th>
<td id="dgm_version" style="white-space:pre"></td>
</tr>
</table>

<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:12px">
<thead><tr><td colspan="2" data-t="general"></td></tr></thead>
<tr>
<th width="30%" data-t="enable"></th>
<td><input type="checkbox" id="dgm_enabled" /></td>
</tr>
<tr>
<th data-t="interval"></th>
<td><input type="text" id="dgm_interval" class="input_6_table" maxlength="5" autocomplete="off" />
<div class="dgm-hint" data-t="intervalHint"></div></td>
</tr>
<tr>
<th data-t="fwDdns"></th>
<td><input type="checkbox" id="dgm_fwddns" />
<div class="dgm-hint" data-t="fwDdnsHint"></div>
<div class="dgm-hint" id="dgm_fwnow"></div></td>
</tr>
<tr>
<th data-t="skipVerify"></th>
<td><input type="checkbox" id="dgm_skipverify" /></td>
</tr>
<tr>
<th data-t="dns"></th>
<td><input type="text" id="dgm_dns" class="input_25_table" autocomplete="off" />
<div class="dgm-hint" data-t="dnsHint"></div></td>
</tr>
</table>

<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:12px">
<tr>
<th width="30%" data-t="config"></th>
<td><div id="dgm_conf_row"><select id="dgm_conf_pick" class="input_option"></select><input type="text" id="dgm_conf_name" class="input_25_table" maxlength="40" autocomplete="off" style="display:none" />
<input type="button" id="dgm_conf_add" class="button_gen dgm-small" data-t="add" value="" />
<input type="button" id="dgm_conf_rename" class="button_gen dgm-small" data-t="rename" value="" />
<input type="button" id="dgm_conf_remove" class="button_gen dgm-small" data-t="remove" value="" />
<input type="button" id="dgm_conf_io" class="button_gen dgm-small" data-t="io" value="" /></div>
<input type="file" id="dgm_conf_file" style="display:none" />
<div id="dgm_io" class="dgm-fold closed" style="max-height:0">
<div class="dgm-io-row"><span data-t="importLabel"></span>
<input type="button" id="dgm_import_file" class="button_gen dgm-small" data-t="fromFile" value="" />
<input type="button" id="dgm_import_clip" class="button_gen dgm-small" data-t="fromClipboard" value="" />
<div id="dgm_paste_box" class="dgm-fold closed" style="max-height:0"><textarea id="dgm_paste" class="dgm-wide" spellcheck="false"></textarea>
<input type="button" id="dgm_paste_go" class="button_gen dgm-small" data-t="importPasted" value="" disabled="disabled" /></div></div>
<div class="dgm-io-row"><span data-t="exportLabel"></span>
<input type="button" id="dgm_export_file" class="button_gen dgm-small" data-t="toFile" value="" disabled="disabled" />
<input type="button" id="dgm_export_clip" class="button_gen dgm-small" data-t="toClipboard" value="" disabled="disabled" /></div>
</div></td>
</tr>
</table>
<div id="dgm_conf"></div>

<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:12px">
<thead><tr><td colspan="2" data-t="webhook"></td></tr></thead>
<tr>
<th width="30%" data-t="whUrl"></th>
<td><input type="text" id="dgm_wh_url" class="input_32_table dgm-wide" autocomplete="off" />
<div class="dgm-hint" data-t="whHint"></div></td>
</tr>
<tr>
<th data-t="whBody"></th>
<td><textarea id="dgm_wh_body" class="dgm-wide" rows="3" spellcheck="false"></textarea></td>
</tr>
<tr>
<th data-t="whHeaders"></th>
<td><textarea id="dgm_wh_headers" class="dgm-wide" rows="2" spellcheck="false"></textarea></td>
</tr>
</table>

<div class="apply_gen">
<span id="dgm_dirty" class="dgm-hint" style="visibility:hidden;margin-right:12px" data-t="dirty"></span>
<input type="button" id="dgm_apply" class="button_gen" data-t="apply" value="" />
</div>

<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:12px">
<thead><tr><td data-t="log"></td></tr></thead>
<tr>
<td>
<pre id="dgm_log"></pre>
<div style="margin-top:6px;text-align:right;padding-right:2%">
<input type="button" id="dgm_clear" class="button_gen" data-t="clearLog" value="" />
</div>
</td>
</tr>
</table>
<div>&nbsp;</div>
</td>
</tr>
</table>
</td>
</tr>
</table>
</td>
<td width="10" align="center" valign="top"></td>
</tr>
</table>
</form>
<div id="footer"></div>
<dialog id="dgm_ask" aria-labelledby="dgm_ask_title">
<h3 id="dgm_ask_title" data-t="removeDns"></h3>
<span id="dgm_ask_text"></span>
<ul id="dgm_ask_list"></ul>
<div>
<input type="button" id="dgm_ask_no" class="button_gen" data-t="cancel" value="" />
<input type="button" id="dgm_ask_yes" class="button_gen dgm-danger" style="margin-left:6px" data-t="removeYes" value="" />
</div>
</dialog>
</body>
</html>
