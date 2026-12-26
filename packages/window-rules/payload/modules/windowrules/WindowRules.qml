pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "rules.js" as Rules
import "engine.js" as Engine

// Saved rules and pick mode. window-rules.json is the source of truth;
// window-rules.lua is generated from it and loaded by hyprland.lua.
Singleton {
    id: root

    property bool picking: false
    property var rules: []
    property bool loaded: false
    property string error: ""

    readonly property string folder: Quickshell.env("HOME") + "/.config/ambxst"
    readonly property string luaPath: folder + "/window-rules.lua"

    function toggle() { picking = !picking; }
    function close() { picking = false; }

    // Adds the rule, or replaces the one with the same id. False if unusable.
    function save(draft) {
        const rule = Rules.normalize(draft);
        if (!rule || !loaded)
            return false;
        const at = rules.findIndex(r => r.id === rule.id);
        store(at < 0 ? rules.concat([rule]) : rules.map((r, i) => i === at ? rule : r));
        return true;
    }

    function remove(id) { store(rules.filter(r => r.id !== id)); }

    function setEnabled(id, enabled) {
        store(rules.map(r => r.id === id ? Object.assign({}, r, { enabled: enabled }) : r));
    }

    function store(next) {
        if (!loaded)
            return;
        rules = next;
        error = "";
        json.setText(JSON.stringify({ version: 1, rules: next }, null, 2) + "\n");
        lua.setText(Rules.buildLua(next, Engine.SOURCE));
    }

    FileView {
        id: json
        path: root.folder + "/window-rules.json"
        printErrors: false
        onLoaded: {
            try {
                root.rules = JSON.parse(text()).rules.map(Rules.normalize).filter(r => r);
                root.loaded = true;
            } catch (e) {
                // Leave a damaged file alone rather than overwrite it.
                root.error = "Could not read window-rules.json, so changes are off until it is fixed.";
                console.warn("window-rules:", root.error, e);
            }
        }
        onLoadFailed: reason => {
            if (reason === FileViewError.FileNotFound)
                root.loaded = true;
            else
                root.error = "Could not open window-rules.json.";
        }
        onSaveFailed: root.error = "Could not save window-rules.json."
    }

    FileView {
        id: lua
        path: root.luaPath
        preload: false
        printErrors: false
        onSaved: loader.exec(["hyprctl", "eval", `dofile(${Rules.luaString(root.luaPath)})`])
        onSaveFailed: root.error = "Could not save window-rules.lua."
    }

    Process {
        id: loader
        stdout: StdioCollector { id: reply }
        onExited: code => {
            if (code !== 0) {
                root.error = "Saved, but Hyprland did not accept the rules.";
                console.warn("window-rules: hyprctl:", reply.text.trim());
            }
        }
    }
}
