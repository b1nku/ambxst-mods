// node tests/rules.test.js   (also checks the Lua side when lua is installed)
const assert = require("assert"), fs = require("fs"), os = require("os"), path = require("path"), { spawnSync } = require("child_process");
const { R, ENGINE } = require("./load.js");
const rule = o => R.normalize(Object.assign({ id: "rule-1", class: "app", title: "Messages", keepSize: true, w: 500, h: 300, keepPosition: true, x: 10, y: 20 }, o));

// [rule title, ignoreCount, window title, expected]
const cases = [
  ["Messages", true, "Messages", true], ["Messages", true, "Messages (1)", true], ["Messages", true, "(3) Messages", true],
  ["Messages", true, "[12] Messages", true], ["Messages", true, "Messages (99+)", true], ["Messages", true, "Messages settings", false],
  ["Messages", true, "My Messages", false], ["Messages", false, "Messages (1)", false], ["*", true, "anything at all", true],
  ["*", true, "", true], ["* - Editor", true, "a.b (x) - Editor", true], ["* - Editor", true, "Editor", false],
  ["50% [a] (b) ^$.?+-", true, "50% [a] (b) ^$.?+-", true], ["50% [a] (b) ^$.?+-", true, "50% [a] (b) ^$x?+-", false],
  ["Håber \"jul\" \\ 日本", true, "Håber \"jul\" \\ 日本 (2)", true]
];
for (const [title, ignoreCount, win, want] of cases)
  assert.equal(R.matches(rule({ title, ignoreCount }), "app", win), want, `${title} vs ${win}`);
assert(!R.matches(rule({}), "other", "Messages"));
assert.equal(R.stripCount("(3) Messages"), "Messages");
for (const [title, want] of [
  ['Rename "2026-12-26T21-55-30+01-00.mp4"', 'Rename "*"'], ["Rename “a b.txt”", "Rename “*”"], ["Delete 'x' now", "Delete '*' now"],
  ["my film.mp4 - mpv", "* - mpv"], ["notes.md — Editor (2)", "* — Editor"], ["Messages (1)", "Messages"],
  ["Bob's and Al's files", "Bob's and Al's files"], ["Release 1.2 - App", "Release 1.2 - App"],
  ["mail.example.com - Browser", "mail.example.com - Browser"], ["a.txt", "a.txt"], ['"a"', '"a"'], ["", ""]
]) {
  assert.equal(R.suggestTitle(title), want);
  if (title) assert(R.matches(rule({ title: want }), "app", title), title);
}
assert(R.matches(rule({ title: R.suggestTitle('Rename "a.txt"') }), "app", 'Rename "other file.png"'));
assert.equal(rule({ title: "" }), null); assert.equal(rule({ w: "abc" }), null); assert.equal(rule({ id: 'x"' }), null);
assert.equal(rule({ keepWorkspace: true, workspace: '2" evil' }), null);
assert.equal(rule({ keepWorkspace: true, workspace: "2", pinned: true }).keepWorkspace, false, "pinned wins over workspace");
assert.equal(R.workspaceRef({ id: 3, name: "3" }), "3"); assert.equal(R.workspaceRef({ id: -98, name: "special:magic" }), "special:magic"); assert.equal(R.workspaceRef({ id: -1337, name: "web" }), "name:web");
const d = R.draftFor({ class: "app", title: "Messages (4)", w: 1, h: 2, relX: 3, relY: 4, workspace: "2", pinned: false }, [rule({})]);
assert.equal(d.title, "Messages"); assert.equal(d.id, "rule-2");

// The same cases through the generated Lua, with a stand-in for Hyprland.
const lua = ["lua", "lua5.4", "luajit"].find(b => spawnSync(b, ["-v"]).status === 0);
if (lua) {
  const f = path.join(fs.mkdtempSync(path.join(os.tmpdir(), "wr-")), "t.lua");
  const stub = `
local on, calls, made = {}, {}, 0
local dsp = setmetatable({}, { __index = function(_, k) return function(a) return k end end })
hl = { dsp = { window = dsp }, dispatch = function(k) calls[#calls + 1] = k end, get_window = function() return { monitor = { x = 0, y = 0 } } end,
  window_rule = function(s) made = made + 1; return { set_enabled = function() made = made - 1 end } end,
  on = function(e, cb) on[e] = cb; return { remove = function() end } end }
`;
  let src = stub;
  cases.forEach(([title, ignoreCount, win, want], i) => {
    src += `do ${R.buildLua([rule({ title, ignoreCount })], ENGINE)}
assert(made == 1, "rules pile up")
calls = {}
on["window.open"]({ class = "app", title = ${want ? '"\\0not yet"' : '"zzz"'}, address = "0x1" })
${title === "*" ? "" : `on["window.title"]({ class = "app", title = ${R.luaString(win)}, address = "0x1" })
assert((#calls > 0) == ${want}, "lua case ${i}: " .. ${R.luaString(title + " vs " + win)})
on["window.title"]({ class = "app", title = ${R.luaString(win)}, address = "0x1" })
assert(${want ? "#calls == 3" : "#calls == 0"}, "applied more than once")`} end\n`;
  });
  fs.writeFileSync(f, src);
  const r = spawnSync(lua, [f], { encoding: "utf8" });
  assert.equal(r.status, 0, r.stderr);
  console.log("rules ok, lua ok");
} else console.log("rules ok (no lua found, engine not checked)");
