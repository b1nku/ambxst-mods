import QtQuick
import qs.modules.theme
import qs.modules.components
import qs.config

// Checkbox in the style of Ambxst's settings.
Item {
    id: root

    property bool checked: false
    signal toggled(bool checked)

    implicitWidth: 26
    implicitHeight: 26
    opacity: enabled ? 1 : 0.4

    Rectangle {
        anchors.fill: parent
        radius: Styling.radius(-6)
        color: Colors.background
        border.width: 1
        border.color: Colors.outlineVariant
        visible: !root.checked
    }

    StyledRect {
        anchors.fill: parent
        variant: "primary"
        radius: Styling.radius(-6)
        visible: root.checked

        Text {
            anchors.centerIn: parent
            text: Icons.accept
            color: Styling.srItem("primary")
            font.family: Icons.font
            font.pixelSize: 14
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
