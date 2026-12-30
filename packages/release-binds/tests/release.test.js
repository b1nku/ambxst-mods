// node tests/release.test.js [path to an Ambxst source tree]
const assert = require("assert"), fs = require("fs"), path = require("path"), os = require("os");
const load = (file, names) => new Function(fs.readFileSync(file, "utf8").replace(/^\.pragma library/m, "") + `; return { ${names} };`)();
const R = load(path.join(__dirname, "../payload/modules/releasebinds/release.js"), "toEditor, toStored");

const run = (args, layouts = []) => ({ id: "command.run", args, layouts });
const release = (argument, layouts = []) => ({ id: "legacy.dispatcher", args: { dispatcher: "exec", argument, flags: "r" }, layouts });
const close = { id: "window.close", args: {}, layouts: [] };

// Stored form, and how the editor shows it. Both directions have to agree.
for (const [name, stored, edited] of [
  ["press and release", [run({ command: "a" }), release("b")], [run({ command: "a", release: "b", onRelease: true })]],
  ["release only", [release("b", ["master"])], [run({ command: "", release: "b", onRelease: true }, ["master"])]],
  ["switched off", [run({ command: "a", release: "b" })], [run({ command: "a", release: "b", onRelease: false })]],
  ["switched off, then another release", [run({ command: "a", release: "b" }), release("c")],
    [run({ command: "a", release: "b", onRelease: false }), run({ command: "", release: "c", onRelease: true })]],
  ["different layouts stay apart", [run({ command: "a" }, ["master"]), release("b", ["dwindle"])],
    [run({ command: "a" }, ["master"]), run({ command: "", release: "b", onRelease: true }, ["dwindle"])]],
  ["among others", [close, run({ command: "a" }), release("b"), run({ command: "c" })],
    [close, run({ command: "a", release: "b", onRelease: true }), run({ command: "c" })]],
]) {
  assert.deepEqual(R.toEditor(stored), edited, name);
  assert.deepEqual(R.toStored(edited), stored, name);
}

// An empty release adds nothing, whatever the switch says.
for (const onRelease of [true, false])
  assert.deepEqual(R.toStored([run({ command: " a ", release: " ", onRelease })]), [run({ command: "a" })]);

// Everything else passes through untouched.
for (const a of [run({ command: "a" }), close, null,
  { id: "legacy.dispatcher", args: { dispatcher: "exec", argument: "a", flags: "le" } }, { id: "legacy.dispatcher", args: { dispatcher: "pin", argument: "", flags: "r" } }]) {
  assert.equal(R.toEditor([a])[0], a);
  assert.equal(R.toStored([a])[0], a);
}

// Ambxst's own code has to understand and keep what is saved.
const source = path.join(process.argv[2] || path.join(os.homedir(), ".local/src/ambxst"), "config/KeybindActions.js");
if (fs.existsSync(source)) {
  const K = load(source, "resolveAction, normalizeCustomBinds");
  assert.deepEqual(K.resolveAction(release("b")), { dispatcher: "exec", argument: "b", flags: "r" });
  assert.deepEqual(K.resolveAction(run({ command: "a", release: "b" })), { dispatcher: "exec", argument: "a", flags: "" });
  const actions = [run({ command: "a", release: "off" }), release("b")];
  const bind = { name: "n", keys: [{ modifiers: ["SUPER"], key: "b" }], actions, enabled: true };
  assert.deepEqual(K.normalizeCustomBinds([bind]).binds[0].actions, actions);
  console.log("release ok, ambxst ok");
} else console.log("release ok (no Ambxst source found)");
