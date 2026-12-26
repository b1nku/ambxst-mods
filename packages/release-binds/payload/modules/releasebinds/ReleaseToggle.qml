import QtQuick
import QtQuick.Layouts
import qs.modules.theme
import qs.modules.components
import qs.config

// "Run when the key is released", for the shortcut editor.
Item {
    id: root

    property bool checked: false
    signal toggled(bool checked)

    Layout.fillWidth: true
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        width: parent.width
        spacing: 12

        Item {
            implicitWidth: 28
            implicitHeight: 28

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
                    font.pixelSize: 15
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: "Run when the key is released"
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overBackground
            }

            Text {
                Layout.fillWidth: true
                text: "To do something while a key is held, add one action for the press and one for the release"
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(-2)
                color: Colors.overSurfaceVariant
                wrapMode: Text.Wrap
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
