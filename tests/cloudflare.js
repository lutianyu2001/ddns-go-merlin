// Stands in for `curl` in `tests/run.sh` and answers as Cloudflare's API does, from the records in the JSON file
// `$CLOUDFLARE`:
// `{token, zones: {<name>: <id>}, records: [{id, zone, type, name, content, comment}], deny: <record id>}`.
// `deny` is a record that may not be changed or deleted.
// Each request is added to `$CLOUDFLARE.log`, with the whole command line, so that the test can look for the token
// there.
"use strict";
const fs = require("fs");
const args = process.argv.slice(2), file = process.env.CLOUDFLARE;
const db = JSON.parse(fs.readFileSync(file, "utf8"));
fs.appendFileSync(file + ".log", args.join(" ") + "\n");
const answer = (result, errors) => {
	console.log(JSON.stringify({ result: result, success: !errors, errors: errors || [], messages: [] }));
	process.exit(0);
};
if (fs.readFileSync(0, "utf8") !== "Authorization: Bearer " + db.token + "\n") {
	answer(null, [{ code: 10000, message: "Authentication error" }]);
}
const method = args[args.indexOf("-X") + 1], url = new URL(args[args.length - 1]), q = url.searchParams;
const path = url.pathname.replace("/client/v4/", "").split("/");
if (path.length === 1) {
	const id = db.zones[q.get("name")];
	answer(id ? [{ id: id, name: q.get("name"), status: "active" }] : []);
}
if (method === "GET") {
	answer(db.records.filter(r => r.zone === path[1] && (db.ignorefilter || (r.type === q.get("type")
		&& r.name === q.get("name") && (!q.has("comment") || r.comment === q.get("comment"))))));
}
if (path[3] === db.deny) { answer(null, [{ code: 9109, message: "Unauthorized to access requested resource" }]); }
if (method === "PATCH") { Object.assign(db.records.find(r => r.id === path[3]), JSON.parse(args[args.indexOf("--data") + 1])); }
else { db.records = db.records.filter(r => r.id !== path[3]); }
fs.writeFileSync(file, JSON.stringify(db));
answer({ id: path[3] });
