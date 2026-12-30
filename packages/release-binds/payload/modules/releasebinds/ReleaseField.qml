import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.modules.theme
import qs.modules.components
import qs.config

// "Play on release", under the command in the shortcut editor.
ColumnLayout {
    id: root

    property string command: ""
    property bool checked: false
    signal edited(string command)
    signal toggled(bool checked)

    Layout.fillWidth: true
    spacing: 6

    Text {
        text: "Play on release"
        font.family: Config.theme.font
        font.pixelSize: Styling.fontSize(-1)
        font.weight: Font.Medium
        color: Colors.overSurfaceVariant
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        StyledRect {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            variant: input.activeFocus ? "focus" : "common"
            radius: Styling.radius(-2)

            TextInput {
                id: input
                anchors.fill: parent
                anchors.margins: 12
                text: root.command
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overBackground
                opacity: root.checked || activeFocus || !text ? 1 : 0.5
                verticalAlignment: Text.AlignVCenter
                selectByMouse: true
                clip: true
                // Not onTextChanged: that also fires when another action is shown.
                onTextEdited: root.edited(text)

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !input.text && !input.activeFocus
                    text: "command to run when the key is let go"
                    font: input.font
                    color: Colors.overSurfaceVariant
                }
            }
        }

        Switch {
            id: control
            checked: root.checked
            padding: 0
            implicitWidth: 40
            implicitHeight: 28
            onToggled: {
                root.toggled(checked);
                checked = Qt.binding(() => root.checked);
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            // Same look as the switches in Ambxst's other settings.
            indicator: Rectangle {
                implicitWidth: 40
                implicitHeight: 20
                y: (control.height - height) / 2
                radius: height / 2
                color: control.checked ? Styling.srItem("overprimary") : Colors.surfaceBright
                border.color: control.checked ? Styling.srItem("overprimary") : Colors.outline

                Behavior on color {
                    enabled: Config.animDuration > 0
                    ColorAnimation {
                        duration: Config.animDuration / 2
                    }
                }

                Rectangle {
                    x: control.checked ? parent.width - width - 2 : 2
                    y: 2
                    width: parent.height - 4
                    height: width
                    radius: width / 2
                    color: control.checked ? Colors.background : Colors.overSurfaceVariant

                    Behavior on x {
                        enabled: Config.animDuration > 0
                        NumberAnimation {
                            duration: Config.animDuration / 2
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            contentItem: null
            background: null
        }
    }
}
