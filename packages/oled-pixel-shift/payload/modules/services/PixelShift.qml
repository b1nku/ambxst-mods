pragma Singleton

import QtQuick
import Quickshell

// OLED pixel shift.
//
// Walks the shell's static chrome (frame, bar, notch, dock, pinned sidebar)
// around a small square, one physical pixel per step, so no hard edge or
// glyph sits on the same subpixels for hours. The position comes from the
// wall clock rather than a counter, so restarts, reloads and suspend never
// reset it back to the centre, and every position gets the same dwell time.
Singleton {
    id: root

    readonly property string modId: "b1nku.oled-pixel-shift"

    // Mod settings (see settings.json). Defaults match the schema.
    property bool enabled: true
    property int radius: 2            // physical pixels
    property int intervalMinutes: 3

    readonly property int effectiveRadius: Math.max(1, Math.min(Math.round(radius), 8))
    readonly property int effectiveInterval: Math.max(1, Math.min(Math.round(intervalMinutes), 120))

    // Serpentine through every point of the (2r+1)x(2r+1) grid, then back the
    // same way, so each move is exactly one pixel horizontally or vertically.
    readonly property var path: {
        const r = root.effectiveRadius;
        const forward = [];
        for (let y = -r; y <= r; y++) {
            const row = [];
            for (let x = -r; x <= r; x++)
                row.push(Qt.point(x, y));
            if ((y + r) % 2 === 1)
                row.reverse();
            for (const p of row)
                forward.push(p);
        }
        const back = forward.slice(1, -1).reverse();
        return forward.concat(back);
    }

    property real tick: 0

    // Current offset in physical pixels. Consumers divide by their window's
    // device pixel ratio so the move stays pixel-aligned at fractional scales.
    readonly property point offset: {
        if (!root.enabled || root.path.length === 0)
            return Qt.point(0, 0);
        return root.path[root.tick % root.path.length];
    }

    function resync() {
        root.tick = Math.floor(Date.now() / (root.effectiveInterval * 60000));
    }

    function applyValue(key, value) {
        if (value === undefined || value === null)
            return;
        if (key === "enabled")
            root.enabled = !!value;
        else if (key === "radius")
            root.radius = Number(value);
        else if (key === "intervalMinutes")
            root.intervalMinutes = Number(value);
        root.resync();
    }

    property int _settingsAttempts: 0

    function loadSettings() {
        root._settingsAttempts++;
        ModsService.getSettings(root.modId, (settings, error) => {
            if (error || !settings) {
                // The backend may not be connected yet right after start.
                if (root._settingsAttempts < 10)
                    settingsRetry.restart();
                return;
            }
            const values = settings.values ?? {};
            for (const key of ["enabled", "radius", "intervalMinutes"])
                root.applyValue(key, values[key]);
        });
    }

    Component.onCompleted: {
        root.resync();
        root.loadSettings();
    }

    Connections {
        target: ModsService
        function onSettingChanged(modId, key, value) {
            if (modId === root.modId)
                root.applyValue(key, value);
        }
    }

    Timer {
        id: settingsRetry
        interval: 2000
        onTriggered: root.loadSettings()
    }

    // Cheap once-a-minute check against the clock. The offset itself only
    // changes at interval boundaries, and it catches up straight after resume.
    Timer {
        interval: 60000
        repeat: true
        running: root.enabled
        onTriggered: root.resync()
    }
}
