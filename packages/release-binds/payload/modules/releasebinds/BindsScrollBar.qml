import QtQuick
import QtQuick.Controls
import qs.modules.theme
import qs.config

// Stays visible while there is something to scroll to.
ScrollBar {
    id: root

    visible: size < 1
    minimumSize: 0.08
    padding: 0

    contentItem: Rectangle {
        implicitWidth: 6
        radius: width / 2
        color: root.pressed || root.hovered ? Styling.srItem("overprimary") : Colors.outline

        Behavior on color {
            enabled: Config.animDuration > 0
            ColorAnimation {
                duration: Config.animDuration / 2
            }
        }
    }
    background: null
}
