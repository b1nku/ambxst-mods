.pragma library
// Ambxst can already run a shortcut on release, but only stores that in its
// general "legacy.dispatcher" form. The editor works with a plain Run Command
// plus `onRelease`; these two translate when a shortcut is opened and saved.
// Without the mod, saved shortcuts keep working.

function isRelease(action) {
    return !!action && action.id === "legacy.dispatcher" && !!action.args
        && action.args.dispatcher === "exec" && action.args.flags === "r";
}

function toEditor(action) {
    if (!isRelease(action))
        return action;
    return { id: "command.run", args: { command: action.args.argument || "", onRelease: true }, layouts: action.layouts || [] };
}

function toStored(action) {
    if (!action || action.id !== "command.run" || !action.args || action.args.onRelease === undefined)
        return action;
    var command = String(action.args.command || "").trim();
    if (action.args.onRelease)
        return { id: "legacy.dispatcher", args: { dispatcher: "exec", argument: command, flags: "r" }, layouts: action.layouts || [] };
    return { id: "command.run", args: { command: command }, layouts: action.layouts || [] };
}
