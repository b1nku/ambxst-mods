import QtQuick
import Quickshell.Io

// Floating windows on the workspaces you can see, from hyprctl. Only asks
// Hyprland while `active`, so it costs nothing when pin mode is off.
Item {
    id: root

    property bool active: false
    property var windows: []    // global coordinates, bottom to top
    property var monitors: ({}) // name -> { x, y, w, h } in the same units
    property real rounding: 20
    property bool ready: false  // windows have been read since the last reset

    function reset() {
        windows = [];
        ready = false;
    }

    function togglePin(address) {
        if (!/^0x[0-9a-f]+$/.test(address))
            return;
        // Show it right away; the refresh below confirms or reverts it.
        windows = windows.map(w => w.address === address ? Object.assign({}, w, { pinned: !w.pinned }) : w);
        pinner.exec(["hyprctl", "dispatch", `hl.dsp.window.pin({ window = "address:${address}" })`]);
    }

    function parse(text) {
        const [clients, monitors, rounded] = JSON.parse(text);
        const shown = new Set();
        const areas = {};
        for (const m of monitors) {
            const turned = m.transform % 2 === 1;
            areas[m.name] = { x: m.x, y: m.y, w: (turned ? m.height : m.width) / m.scale, h: (turned ? m.width : m.height) / m.scale };
            shown.add(m.activeWorkspace.id);
            if (m.specialWorkspace && m.specialWorkspace.id)
                shown.add(m.specialWorkspace.id);
        }
        if (JSON.stringify(areas) !== JSON.stringify(root.monitors))
            root.monitors = areas;
        if (rounded.int !== undefined)
            rounding = rounded.int;
        const list = clients
            .filter(c => c.floating && c.mapped && !c.hidden && !c.fullscreen && (c.pinned || shown.has(c.workspace.id)))
            .map(c => ({ address: c.address, x: c.at[0], y: c.at[1], w: c.size[0], h: c.size[1], pinned: c.pinned }));
        // hyprctl lists windows bottom to top; pinned ones are drawn above the rest.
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
                if (pinner.running)
                    return;
                try {
                    root.parse(text);
                } catch (e) {
                    console.warn("pin-blob: could not read windows:", e);
                }
            }
        }
    }

    Process {
        id: pinner
        onExited: code => {
            if (code !== 0)
                console.warn("pin-blob: hyprctl could not change the pin");
            // Pinning also closes pin mode; do not start polling again then.
            if (root.active)
                poll.restart();
        }
    }

    Timer {
        id: poll
        interval: 300
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!pinner.running) reader.running = true
    }
}
