pragma Singleton
import QtQuick
import Quickshell.Io

// Whether the key is held. `ambxst run battery-vial` starts it. Hyprland then
// watches the keys and runs `ambxst run battery-vial-release` when one is let go.
QtObject {
    id: root
    property bool held: false

    function press() {
        held = true;
        limit.restart();
        const path = Qt.resolvedUrl("watch_keys.lua").toString().replace("file://", "");
        watcher.exec(["hyprctl", "eval", `dofile(${JSON.stringify(path)})`]);
    }
    function release() { held = false; }

    // Without a Lua config this fails, and a release shortcut has to do the job.
    property Process watcher: Process {
        onExited: code => {
            if (code !== 0)
                console.warn("battery-vial: Hyprland cannot watch the keys, a release shortcut is needed");
        }
    }

    // Never stay on if a release gets lost.
    property Timer limit: Timer {
        interval: 15000
        running: root.held
        onTriggered: root.held = false
    }
}
