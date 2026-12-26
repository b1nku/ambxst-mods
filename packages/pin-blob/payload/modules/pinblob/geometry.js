.pragma library
// Walks the outline of a rounded rectangle. `s` is the distance in px along the
// outline, clockwise, starting where the top edge leaves the top-left corner.

function clampRadius(w, h, r) { return Math.max(0.001, Math.min(r, w / 2, h / 2)); }

function perimeter(w, h, r) {
    r = clampRadius(w, h, r);
    return 2 * (w - 2 * r) + 2 * (h - 2 * r) + 2 * Math.PI * r;
}

function wrap(s, per) { return ((s % per) + per) % per; }

// Shortest signed way from a to b around the outline.
function delta(a, b, per) {
    var d = wrap(b - a, per);
    return d > per / 2 ? d - per : d;
}

// Point on the outline and its outward normal.
function pointAt(s, w, h, r) {
    r = clampRadius(w, h, r);
    var sw = w - 2 * r, sh = h - 2 * r, arc = Math.PI * r / 2;
    s = wrap(s, perimeter(w, h, r));
    function corner(cx, cy, a) {
        return { x: cx + r * Math.cos(a), y: cy + r * Math.sin(a), nx: Math.cos(a), ny: Math.sin(a) };
    }
    if (s < sw) return { x: r + s, y: 0, nx: 0, ny: -1 };
    s -= sw;
    if (s < arc) return corner(w - r, r, -Math.PI / 2 + s / r);
    s -= arc;
    if (s < sh) return { x: w, y: r + s, nx: 1, ny: 0 };
    s -= sh;
    if (s < arc) return corner(w - r, h - r, s / r);
    s -= arc;
    if (s < sw) return { x: w - r - s, y: h, nx: 0, ny: 1 };
    s -= sw;
    if (s < arc) return corner(r, h - r, Math.PI / 2 + s / r);
    s -= arc;
    if (s < sh) return { x: 0, y: h - r - s, nx: -1, ny: 0 };
    s -= sh;
    return corner(r, r, Math.PI + s / r);
}

// Nearest outline position to a point, and how far away it is.
function project(px, py, w, h, r) {
    r = clampRadius(w, h, r);
    var sw = w - 2 * r, sh = h - 2 * r, arc = Math.PI * r / 2;
    var right = px > w / 2, low = py > h / 2;
    var cx = right ? w - r : r, cy = low ? h - r : r;
    var s;
    if ((right ? px > cx : px < cx) && (low ? py > cy : py < cy)) {
        var a = Math.atan2(py - cy, px - cx);
        if (right && !low) s = sw + (a + Math.PI / 2) * r;
        else if (right) s = sw + arc + sh + a * r;
        else if (low) s = 2 * sw + 2 * arc + sh + (a - Math.PI / 2) * r;
        else s = 2 * sw + 3 * arc + 2 * sh + (a + Math.PI) * r;
    } else {
        var dx = right ? w - px : px, dy = low ? h - py : py;
        var x = Math.max(r, Math.min(w - r, px)), y = Math.max(r, Math.min(h - r, py));
        if (dy <= dx) s = low ? sw + 2 * arc + sh + (w - r - x) : x - r;
        else s = right ? sw + arc + (y - r) : 2 * sw + 3 * arc + sh + (h - r - y);
    }
    var p = pointAt(s, w, h, r);
    return { s: s, x: p.x, y: p.y, nx: p.nx, ny: p.ny, dist: Math.hypot(px - p.x, py - p.y) };
}
