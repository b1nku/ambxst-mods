.pragma library
// Drawing and small sums for the cassettes. The shapes match the Tapes app.

/** Every tape keeps its colour, and it is the same one the app gives it. */
function shell(path) {
    let h = 7;
    for (const c of path || "")
        h = (Math.imul(h, 31) + c.charCodeAt(0)) >>> 0;
    return h % 6;
}

function time(s) {
    if (s === undefined || s === null || !isFinite(s))
        return "";
    const t = Math.floor(s), two = n => String(n).padStart(2, "0");
    return (t >= 3600 ? Math.floor(t / 3600) + ":" + two(Math.floor(t / 60) % 60) : String(Math.floor(t / 60))) + ":" + two(t % 60);
}

function image(box, body) {
    return "data:image/svg+xml;utf8," + encodeURIComponent("<svg xmlns='http://www.w3.org/2000/svg' viewBox='" + box + "'>" + body + "</svg>");
}

/** The shell and its paper label. p: shell, print, label, ink, side */
function body(p) {
    let s = "<path d='M20 16H636l14 14V406l-8 14H32L12 402V24z' fill='" + p.side + "'/>"
        + "<rect x='4' y='4' width='632' height='400' rx='16' fill='" + p.shell + "' stroke='" + p.ink + "' stroke-width='4'/>"
        + "<rect x='14' y='14' width='612' height='380' rx='10' fill='none' stroke='" + p.print + "' stroke-opacity='.35' stroke-width='1.5'/>";
    for (const [x, y] of [[26, 26], [614, 26], [26, 382], [614, 382]])
        s += "<circle cx='" + x + "' cy='" + y + "' r='7.5' fill='" + p.print + "' stroke='" + p.ink + "' stroke-width='2'/>"
            + "<path d='M" + (x - 4) + " " + (y - 4) + "l8 8M" + (x + 4) + " " + (y - 4) + "l-8 8' stroke='" + p.ink + "' stroke-width='1.8'/>";
    s += "<rect x='44' y='28' width='552' height='274' rx='9' fill='" + p.label + "' stroke='" + p.ink + "' stroke-width='3'/>"
        + "<path d='M45.5 146H594.5v14H45.5z' fill='" + p.shell + "'/><path d='M45.5 163H594.5v6H45.5zM45.5 255H594.5v6H45.5z' fill='" + p.ink + "'/>"
        + "<path d='M45.5 172H594.5v80H45.5z' fill='" + p.shell + "' fill-opacity='.28'/>"
        + "<path d='M118 78H580M118 116H580' stroke='" + p.ink + "' stroke-opacity='.45'/>"
        + "<rect x='132' y='158' width='376' height='108' rx='54' fill='" + p.label + "' stroke='" + p.ink + "' stroke-width='3'/>"
        + "<path d='M136 403l22-78H482l22 78z' fill='" + p.shell + "' stroke='" + p.ink + "' stroke-width='3.5'/><path d='M136 403l22-78H482l22 78z' fill='#000' fill-opacity='.1'/>";
    for (const [x, r] of [[196, 9], [444, 9], [252, 6], [388, 6]])
        s += "<circle cx='" + x + "' cy='376' r='" + r + "' fill='" + p.ink + "' stroke='" + p.print + "' stroke-width='1.5'/>";
    s += "<rect x='309' y='352' width='22' height='22' rx='2' fill='none' stroke='" + p.print + "' stroke-opacity='.5' stroke-width='2'/>"
        + "<rect x='56' y='38' width='50' height='50' rx='4' fill='" + p.shell + "' stroke='" + p.ink + "' stroke-width='2'/>";
    return image("0 0 652 422", s);
}

/** Over the tape: the window's frame, with its corners filled in. */
function frame(p) {
    return image("180 158 280 108",
        "<path fill-rule='evenodd' d='M184 162H456V262H184zM198 164a12 12 0 0 0-12 12v72a12 12 0 0 0 12 12h244a12 12 0 0 0 12-12v-72a12 12 0 0 0-12-12z' fill='" + p.label + "'/>"
        + "<path d='M259.300 164L323.300 260H373.300L309.300 164z' fill='#fff' fill-opacity='.07'/>"
        + "<path d='M290 164v10M320 164v14M350 164v10M290 260v-10M320 260v-14M350 260v-10' stroke='" + p.label + "' stroke-width='2'/>"
        + "<rect x='186' y='164' width='268' height='96' rx='12' fill='none' stroke='" + p.ink + "' stroke-width='3'/>");
}

function hub(p) {
    let s = "<circle r='30' fill='" + p.label + "' stroke='" + p.ink + "' stroke-width='3'/><circle r='19' fill='" + p.ink + "'/>";
    for (let d = 0; d < 360; d += 60)
        s += "<rect x='-3' y='-22' width='6' height='11' fill='" + p.label + "' transform='rotate(" + d + ")'/>";
    return image("-32 -32 64 64", s + "<circle cy='-23.5' r='2.6' fill='" + p.shell + "'/>");
}

/** Light catching the clear door. */
function glare() {
    return image("0 0 652 422", "<path d='M150 0H222L62 422H-10zM250 0H270L110 422H90z' fill='#fff' fill-opacity='.17'/>");
}
