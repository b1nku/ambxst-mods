pragma Singleton
import QtQuick

// Whether the key is held. `ambxst run battery-vial` on press and
// `ambxst run battery-vial-release` on release.
QtObject {
    id: root
    property bool held: false
    function press() { held = true; }
    function release() { held = false; }

    // Never stay on if a release gets lost.
    property Timer limit: Timer {
        interval: 15000
        running: root.held
        onTriggered: root.held = false
    }
}
