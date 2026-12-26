import QtQuick
import Quickshell.Io
import "rules.js" as Rules

// Floating windows on the visible workspaces, read from hyprctl while `active`.
Item {
    id: root

    property bool active: false
    property bool ready: false
    property var windows: []    // global coordinates, bottom to top
    property var monitors: ({}) // name -> { x, y, w, h }
    property real rounding: 20

    function reset() {
        windows = [];
        ready = false;
    }

    function parse(text) {
        const [clients, mons, rounded] = JSON.parse(text);
        const shown = new Set(), areas = {}, byId = {};
        for (const m of mons) {
            const turned = m.transform % 2 === 1;
            areas[m.name] = { x: m.x, y: m.y, w: (turned ? m.height : m.width) / m.scale, h: (turned ? m.width : m.height) / m.scale };
            byId[m.id] = areas[m.name];
            shown.add(m.activeWorkspace.id);
            if (m.specialWorkspace && m.specialWorkspace.id)
                shown.add(m.specialWorkspace.id);
        }
        if (JSON.stringify(areas) !== JSON.stringify(monitors))
            monitors = areas;
        if (rounded.int !== undefined)
            rounding = rounded.int;
        const list = clients
            .filter(c => c.floating && c.mapped && !c.hidden && !c.fullscreen && c.class !== "" && (c.pinned || shown.has(c.workspace.id)))
            .map(c => {
                const m = byId[c.monitor] ?? { x: 0, y: 0 };
                return {
                    address: c.address, class: c.class, title: c.title, pinned: c.pinned,
                    x: c.at[0], y: c.at[1], w: c.size[0], h: c.size[1],
                    relX: c.at[0] - m.x, relY: c.at[1] - m.y,
                    workspace: Rules.workspaceRef(c.workspace)
                };
            });
        const next = list.filter(w => !w.pinned).concat(list.filter(w => w.pinned));
        if (JSON.stringify(next) !== JSON.stringify(windows))
            windows = next;
        ready = true;
    }

    Process {
        id: reader
        command: ["sh", "-c", "printf '['; hyprctl clients -j; printf ','; hyprctl monitors -j; printf ','; hyprctl getoption decoration:rounding -j; printf ']'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.parse(text);
                } catch (e) {
                    console.warn("window-rules: could not read windows:", e);
                }
            }
        }
    }

    Timer {
        interval: 300
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }
}
