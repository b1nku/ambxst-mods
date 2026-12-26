// node tests/geometry.test.js
const fs = require("fs"), path = require("path"), assert = require("assert");
const src = fs.readFileSync(path.join(__dirname, "../payload/modules/pinblob/geometry.js"), "utf8").replace(".pragma library", "");
const G = new Function(src + "; return { perimeter, wrap, delta, pointAt, project };")();
for (const [w, h, r] of [[500, 300, 20], [80, 400, 20], [300, 200, 0], [40, 40, 20]]) {
  const per = G.perimeter(w, h, r);
  let prev = G.pointAt(0, w, h, r);
  for (let i = 1; i <= 4000; i++) {
    const s = per * i / 4000, p = G.pointAt(s, w, h, r);
    assert(Math.hypot(p.x - prev.x, p.y - prev.y) < per / 4000 + 0.01, `gap at ${s} in ${w}x${h}`);
    prev = p;
    if (r < 1) continue;
    for (const off of [-3, 0, 25]) {
      const q = G.project(p.x + p.nx * off, p.y + p.ny * off, w, h, r);
      assert(Math.abs(G.delta(q.s, s, per)) < 0.01 && Math.abs(q.dist - Math.abs(off)) < 0.01, `round trip ${s} ${off} ${w}x${h}`);
    }
  }
}
assert.equal(G.delta(10, 990, 1000), -20);
console.log("geometry ok");
