//@ pragma UseQApplication
// Try pin mode without installing the mod:  qs -p preview.qml
// Esc, right click, or a click away from a blob closes it.
import QtQuick
import Quickshell
import Quickshell.Io
import "payload/modules/pinblob"

ShellRoot {
    id: shell
    property bool open: true
    property var palette: ({})

    function close() {
        open = false;
        quit.start();
    }

    // Let the blobs sink back before quitting.
    Timer { id: quit; interval: 350; onTriggered: Qt.quit() }
    // Automated checks only: closes by itself.
    Timer { interval: Number(Quickshell.env("PINBLOB_QUIT_MS") || 0); running: interval > 0; onTriggered: shell.close() }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/ambxst/colors.json"
        onLoaded: shell.palette = JSON.parse(text())
    }

    FloatingWindows { id: windowSource; active: shell.open }

    Variants {
        model: Quickshell.screens

        PinBlobPanel {
            required property var modelData
            screen: modelData
            active: shell.open
            source: windowSource
            surfaceColor: shell.palette.surface ?? "#2e2e2e"
            accentColor: shell.palette.primary ?? "#a2a130"
            accentTextColor: shell.palette.overPrimary ?? "#2e2d08"
            onDismissed: shell.close()

            Rectangle {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 40 }
                width: hint.width + 32
                height: hint.height + 18
                radius: height / 2
                color: shell.palette.surface ?? "#2e2e2e"
                opacity: shell.open ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200 } }
                Text {
                    id: hint
                    anchors.centerIn: parent
                    text: windowSource.windows.length ? "Move to the edge of a floating window and click to pin · Esc to leave" : "No floating windows here · Super+V floats one · Esc to leave"
                    color: shell.palette.overBackground ?? "#ebdbb2"
                    font.pixelSize: 14
                }
            }
        }
    }
}
