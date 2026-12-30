.pragma library
// Ambxst can already run a shortcut on release, but only as a separate action
// in its general "legacy.dispatcher" form. The editor shows a press and its
// release as one Run Command with two extra args: `release` (the command) and
// `onRelease` (the switch). These translate a shortcut's whole action list when
// it is opened and saved. Without the mod, saved shortcuts keep working.

function isRelease(action) {
    return !!action && action.id === "legacy.dispatcher" && !!action.args
        && action.args.dispatcher === "exec" && action.args.flags === "r";
}

function sameLayouts(a, b) {
    return JSON.stringify((a.layouts || []).slice().sort()) === JSON.stringify((b.layouts || []).slice().sort());
}

function merged(command, release, on, layouts) {
    return { id: "command.run", args: { command: command, release: release, onRelease: on }, layouts: layouts || [] };
}

function toEditor(actions) {
    var out = [];
    for (var i = 0; i < actions.length; i++) {
        var action = actions[i], next = actions[i + 1];
        if (isRelease(action)) {
            out.push(merged("", action.args.argument || "", true, action.layouts));
        } else if (action && action.id === "command.run" && action.args && action.args.release) {
            // Switched off: the command was kept, but nothing runs it.
            out.push(merged(action.args.command || "", action.args.release, false, action.layouts));
        } else if (action && action.id === "command.run" && isRelease(next) && sameLayouts(action, next)) {
            out.push(merged((action.args && action.args.command) || "", next.args.argument || "", true, action.layouts));
            i++;
        } else {
            out.push(action);
        }
    }
    return out;
}

function toStored(actions) {
    var out = [];
    for (var i = 0; i < actions.length; i++) {
        var action = actions[i], args = action && action.args;
        if (!action || action.id !== "command.run" || !args || (args.release === undefined && args.onRelease === undefined)) {
            out.push(action);
            continue;
        }
        var command = String(args.command || "").trim(), release = String(args.release || "").trim();
        var layouts = action.layouts || [];
        var on = args.onRelease === true && release !== "";
        if (command !== "" || !on) {
            var press = { command: command };
            if (release !== "" && !on)
                press.release = release;
            out.push({ id: "command.run", args: press, layouts: layouts });
        }
        if (on)
            out.push({ id: "legacy.dispatcher", args: { dispatcher: "exec", argument: release, flags: "r" }, layouts: layouts.slice() });
    }
    return out;
}
