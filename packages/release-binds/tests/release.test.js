// node tests/release.test.js [path to an Ambxst source tree]
const assert = require("assert"), fs = require("fs"), path = require("path"), os = require("os");
const load = (file, names) => new Function(fs.readFileSync(file, "utf8").replace(/^\.pragma library/m, "") + `; return { ${names} };`)();
const R = load(path.join(__dirname, "../payload/modules/releasebinds/release.js"), "isRelease, toEditor, toStored");

const stored = { id: "legacy.dispatcher", args: { dispatcher: "exec", argument: "ambxst run x", flags: "r" }, layouts: ["master"] };
const edited = { id: "command.run", args: { command: "ambxst run x", onRelease: true }, layouts: ["master"] };
assert.deepEqual(R.toEditor(stored), edited);
assert.deepEqual(R.toStored(edited), stored);
assert.deepEqual(R.toStored({ id: "command.run", args: { command: "a", onRelease: false }, layouts: [] }), { id: "command.run", args: { command: "a" }, layouts: [] });

// Everything else passes through untouched.
for (const a of [{ id: "command.run", args: { command: "a" }, layouts: [] }, { id: "window.close", args: {}, layouts: [] },
  { id: "legacy.dispatcher", args: { dispatcher: "exec", argument: "a", flags: "le" } }, { id: "legacy.dispatcher", args: { dispatcher: "pin", argument: "", flags: "r" } }, null]) {
  assert.equal(R.toEditor(a), a);
  assert.equal(R.toStored(a), a);
}

// Ambxst's own code has to understand and keep what is saved.
const source = path.join(process.argv[2] || path.join(os.homedir(), ".local/src/ambxst"), "config/KeybindActions.js");
if (fs.existsSync(source)) {
  const K = load(source, "resolveAction, normalizeCustomBinds");
  assert.deepEqual(K.resolveAction(stored), { dispatcher: "exec", argument: "ambxst run x", flags: "r" });
  const bind = { name: "n", keys: [{ modifiers: ["SUPER"], key: "b" }], actions: [stored], enabled: true };
  assert(JSON.stringify(K.normalizeCustomBinds([bind])).includes('"flags":"r"'));
  console.log("release ok, ambxst ok");
} else console.log("release ok (no Ambxst source found)");
