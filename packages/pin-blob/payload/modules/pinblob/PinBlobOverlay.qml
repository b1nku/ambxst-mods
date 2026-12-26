import QtQuick
import Quickshell
import qs.modules.theme

// Ambxst's side of pin mode: shell colours and icons, one overlay per screen.
// The overlays only exist while pin mode is on or closing.
Scope {
    id: root

    property bool shown: false

    Connections {
        target: PinBlobState
        function onActiveChanged() {
            if (PinBlobState.active)
                root.shown = true;
            else
                closing.restart();
        }
    }

    // Give the blobs time to sink back into the border.
    Timer {
        id: closing
        interval: 400
        onTriggered: {
            if (PinBlobState.active)
                return;
            root.shown = false;
            windowSource.reset();
        }
    }

    // Nothing to pin: say so, then get out of the way.
    Timer {
        interval: 1600
        running: PinBlobState.active && windowSource.ready && windowSource.windows.length === 0
        onTriggered: PinBlobState.close()
    }

    FloatingWindows {
        id: windowSource
        active: PinBlobState.active
    }

    Variants {
        model: root.shown ? Quickshell.screens : []

        PinBlobPanel {
            required property var modelData
            screen: modelData
            active: PinBlobState.active
            source: windowSource
            surfaceColor: Colors.surface
            accentColor: Colors.primary
            accentTextColor: Colors.overPrimary
            iconFont: Icons.font
            onDismissed: PinBlobState.close()

            Rectangle {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 40 }
                width: hint.width + 32
                height: hint.height + 18
                radius: height / 2
                color: Colors.surface
                opacity: PinBlobState.active && windowSource.ready && windowSource.windows.length === 0 ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 200 } }

                Text {
                    id: hint
                    anchors.centerIn: parent
                    text: "No floating windows here"
                    color: Colors.overBackground
                    font.pixelSize: 14
                }
            }
        }
    }
}
