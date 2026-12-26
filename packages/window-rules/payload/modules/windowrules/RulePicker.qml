import QtQuick
import Quickshell

// Pick mode (ambxst run window-rules). Overlays exist only while it is on.
Scope {
    id: root

    property bool shown: false

    Connections {
        target: WindowRules
        function onPickingChanged() {
            if (WindowRules.picking)
                root.shown = true;
            else
                closing.restart();
        }
    }

    Timer {
        id: closing
        interval: 200
        onTriggered: {
            if (WindowRules.picking)
                return;
            root.shown = false;
            windowSource.reset();
        }
    }

    Timer {
        interval: 1600
        running: WindowRules.picking && windowSource.ready && windowSource.windows.length === 0
        onTriggered: WindowRules.close()
    }

    RuleWindows {
        id: windowSource
        active: WindowRules.picking
    }

    Variants {
        model: root.shown ? Quickshell.screens : []

        RulePickerPanel {
            required property var modelData
            screen: modelData
            active: WindowRules.picking
            source: windowSource
        }
    }
}
