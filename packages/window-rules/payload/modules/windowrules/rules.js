.pragma library
// Rule logic without any QML, so node can test it.
//
// A rule: { id, enabled, class, title, ignoreCount, keepSize, w, h,
//           keepPosition, x, y, keepWorkspace, workspace, pinned }
// `title` may contain * for "anything". Positions are relative to the monitor.

var COUNT_BEFORE = /^[(\[]\d+\+?[)\]] /;
var COUNT_AFTER = / [(\[]\d+\+?[)\]]$/;

// "(3) Messages" and "Messages (3)" -> "Messages"
function stripCount(title) {
    return title.replace(COUNT_BEFORE, "").replace(COUNT_AFTER, "");
}

// The title a new rule starts with. Counts are dropped, and names that differ
// each time become *: Rename "a.txt" -> Rename "*", a.mp4 - mpv -> * - mpv
function suggestTitle(title) {
    var plain = stripCount(title.replace(/[\r\n]+/g, " "));
    var open = plain.replace(/"[^"]+"/g, '"*"').replace(/“[^”]+”/g, "“*”").replace(/«[^»]+»/g, "«*»")
        .replace(/‘[^’]+’/g, "‘*’").replace(/(^|\s)'[^']+'(?=\s|$)/g, "$1'*'");
    open = open.split(/( [-–—] )/).map(function (part) { return isFileName(part) ? "*" : part; }).join("");
    // Never widen a rule to every window of the app.
    return /[^*\s"'“”«»‘’–—-]/.test(open) ? open : plain;
}

function isFileName(text) {
    return /[^.\s]\.[a-z][a-z0-9]{0,4}$/i.test(text) && !/^\S+\.(com|org|net|io|dev|app|tv|gg)$/i.test(text);
}

function escapeRegex(text) {
    return text.replace(/[\\^$.|?*+()\[\]{}]/g, "\\$&");
}

function titleRegex(rule) {
    var body = rule.title.split("*").map(escapeRegex).join(".*");
    if (rule.ignoreCount)
        body = "(?:[(\\[]\\d+\\+?[)\\]] )?" + body + "(?: [(\\[]\\d+\\+?[)\\]])?";
    return "^" + body + "$";
}

function classRegex(rule) {
    return "^" + escapeRegex(rule.class) + "$";
}

function matches(rule, windowClass, title) {
    return rule.class === windowClass && new RegExp(titleRegex(rule)).test(title);
}

// The rule that decides for a window: Hyprland lets later rules win.
function findFor(rules, windowClass, title) {
    for (var i = rules.length - 1; i >= 0; i--)
        if (matches(rules[i], windowClass, title))
            return rules[i];
    return null;
}

function workspaceRef(workspace) {
    if (workspace.id > 0)
        return String(workspace.id);
    return workspace.name.indexOf("special") === 0 ? workspace.name : "name:" + workspace.name;
}

function newId(rules) {
    var n = 1;
    while (rules.some(function (r) { return r.id === "rule-" + n; }))
        n++;
    return "rule-" + n;
}

// A first draft from a window as it is now. Nothing optional is ticked but
// size and position, unless the window is pinned.
function draftFor(win, rules) {
    var title = suggestTitle(win.title);
    return {
        id: newId(rules), enabled: true, "class": win.class, title: title === "" ? "*" : title, ignoreCount: true,
        keepSize: true, w: win.w, h: win.h,
        keepPosition: true, x: win.relX, y: win.relY,
        keepWorkspace: false, workspace: win.workspace,
        pinned: win.pinned
    };
}

function integer(value, low, high) {
    var n = Math.round(Number(value));
    return isFinite(n) ? Math.max(low, Math.min(high, n)) : null;
}

// Returns a clean copy, or null when the rule cannot be used.
function normalize(rule) {
    if (!rule || typeof rule !== "object")
        return null;
    var c = {
        id: String(rule.id || ""), enabled: rule.enabled !== false,
        "class": String(rule.class || ""), title: String(rule.title || "").replace(/[\r\n]+/g, " "),
        ignoreCount: rule.ignoreCount !== false,
        keepSize: !!rule.keepSize, w: integer(rule.w, 20, 20000), h: integer(rule.h, 20, 20000),
        keepPosition: !!rule.keepPosition, x: integer(rule.x, -20000, 20000), y: integer(rule.y, -20000, 20000),
        keepWorkspace: !!rule.keepWorkspace && !rule.pinned, workspace: String(rule.workspace || "").trim(),
        pinned: !!rule.pinned
    };
    if (!/^rule-\d+$/.test(c.id) || c.class === "" || c.title === "")
        return null;
    if (c.keepSize && (c.w === null || c.h === null) || c.keepPosition && (c.x === null || c.y === null))
        return null;
    if (c.keepWorkspace && !/^([1-9]\d*|special(:[^\s"]+)?|name:[^"\r\n]+)$/.test(c.workspace))
        return null;
    return c;
}

function summary(rule) {
    var parts = ["floating"];
    if (rule.keepSize) parts.push(rule.w + " × " + rule.h);
    if (rule.keepPosition) parts.push("at " + rule.x + ", " + rule.y);
    if (rule.pinned) parts.push("pinned");
    else if (rule.keepWorkspace) parts.push("workspace " + rule.workspace.replace(/^name:/, ""));
    return parts.join(" · ");
}

function luaString(text) {
    return '"' + text.replace(/[\\"\x00-\x1f]/g, function (c) {
        return "\\" + ("00" + c.charCodeAt(0)).slice(-3);
    }) + '"';
}

function buildLua(rules, engine) {
    var rows = rules.filter(function (r) { return r.enabled; }).map(function (r) {
        var f = ["id = " + luaString(r.id), "class = " + luaString(r.class), "title = " + luaString(r.title),
            "ignore_count = " + r.ignoreCount, "class_regex = " + luaString(classRegex(r)), "title_regex = " + luaString(titleRegex(r))];
        if (r.keepSize) f.push("w = " + r.w, "h = " + r.h);
        if (r.keepPosition) f.push("x = " + r.x, "y = " + r.y);
        if (r.pinned) f.push("pin = true");
        else if (r.keepWorkspace) f.push("workspace = " + luaString(r.workspace));
        return "\t{ " + f.join(", ") + " },\n";
    });
    return "-- Written by the Ambxst \"Window rules\" mod. Edit rules in its settings; changes here are overwritten.\n"
        + "local rules = {\n" + rows.join("") + "}\n" + engine;
}
