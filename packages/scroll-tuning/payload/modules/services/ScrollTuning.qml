pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Turns a wheel event into "notches" for sliders and dials.
//
// The stock handlers moved one full step per event, whatever its size. A mouse
// wheel sends one event per click, but a touchpad sends dozens of tiny events
// per swipe, so a short swipe pinned the value at 0 or 100%. With natural
// scrolling on, the touchpad's direction is also flipped, so swiping up
// lowered the value.
//
// notches() returns a signed, possibly fractional count: 1.0 is one mouse-wheel
// click. Touchpad input is scaled by the sensitivity setting, and natural
// scrolling is undone so a finger moving up always means "more".
Singleton {
    id: root

    readonly property string modId: "b1nku.scroll-tuning"

    // Mod settings (see settings.json). Defaults match the schema.
    property int touchpadSensitivity: 25   // percent of a mouse click per wheel notch of touchpad travel
    property int mouseSensitivity: 100     // percent; 100 = stock behaviour
    property bool followFingers: true
    property bool reverse: false

    // Natural scrolling as the compositor has it. Qt is meant to report this
    // as wheel.inverted, but under Hyprland it doesn't, so ask Hyprland
    // directly. Other compositors: both stay false and wheel.inverted is used.
    property bool touchpadNatural: false
    property bool mouseNatural: false
    property double _naturalCheckedAt: 0

    function refreshNatural() {
        root._naturalCheckedAt = Date.now();
        if (!naturalProc.running)
            naturalProc.running = true;
    }

    Process {
        id: naturalProc
        command: ["sh", "-c", "command -v hyprctl >/dev/null || exit 0; hyprctl getoption input:touchpad:natural_scroll -j; echo; hyprctl getoption input:natural_scroll -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.split("\n")) {
                    let obj = null;
                    try {
                        obj = JSON.parse(line);
                    } catch (e) {
                        continue;
                    }
                    if (!obj || obj.bool === undefined)
                        continue;
                    if (obj.option === "input:touchpad:natural_scroll")
                        root.touchpadNatural = !!obj.bool;
                    else if (obj.option === "input:natural_scroll")
                        root.mouseNatural = !!obj.bool;
                }
            }
        }
    }

    function notches(wheel): real {
        if (!wheel || !wheel.angleDelta)
            return 0;
        const d = wheel.angleDelta.y;
        if (!d)
            return 0;
        // Qt only fills pixelDelta for continuous (touchpad) scrolling.
        const touchpad = !!wheel.pixelDelta && wheel.pixelDelta.y !== 0;
        let n = d / 120 * (touchpad ? root.touchpadSensitivity : root.mouseSensitivity) / 100;
        // Re-check now and then so a changed compositor setting is picked up.
        if (Date.now() - root._naturalCheckedAt > 30000)
            root.refreshNatural();
        const natural = wheel.inverted || (touchpad ? root.touchpadNatural : root.mouseNatural);
        if (root.followFingers && natural)
            n = -n;
        if (root.reverse)
            n = -n;
        return n;
    }

    // Convenience: value moved by `step` per notch, clamped to [lo, hi].
    function apply(value: real, step: real, wheel, lo: real, hi: real): real {
        const low = lo === undefined ? 0 : lo;
        const high = hi === undefined ? 1 : hi;
        return Math.max(low, Math.min(high, value + step * root.notches(wheel)));
    }

    function applyValue(key, value) {
        if (value === undefined || value === null)
            return;
        if (key === "touchpadSensitivity")
            root.touchpadSensitivity = Math.max(1, Math.min(400, Math.round(Number(value))));
        else if (key === "mouseSensitivity")
            root.mouseSensitivity = Math.max(1, Math.min(400, Math.round(Number(value))));
        else if (key === "followFingers")
            root.followFingers = !!value;
        else if (key === "reverse")
            root.reverse = !!value;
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
            for (const key of ["touchpadSensitivity", "mouseSensitivity", "followFingers", "reverse"])
                root.applyValue(key, values[key]);
        });
    }

    Component.onCompleted: {
        root.refreshNatural();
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
}
