pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.modules.theme
import qs.modules.components
import qs.modules.widgets.dashboard.controls
import qs.config
import "rules.js" as Rules

// The "Window rules" section in Ambxst's settings.
Item {
    id: root

    property int maxContentWidth: 480
    readonly property int contentWidth: Math.min(width, maxContentWidth)
    property string editing: ""

    Flickable {
        anchors.fill: parent
        contentHeight: column.implicitHeight + 16
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: column
            width: root.contentWidth
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            PanelTitlebar {
                title: "Window rules"
                actions: [
                    {
                        icon: Icons.plus,
                        tooltip: "Pick a window",
                        onClicked: function () { WindowRules.picking = true; }
                    }
                ]
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: WindowRules.error !== "" ? WindowRules.error : WindowRules.rules.length === 0 ? "No rules yet. Press + and click a floating window to save how it opens." : ""
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(-1)
                color: WindowRules.error !== "" ? Colors.error : Colors.overSurfaceVariant
                wrapMode: Text.Wrap
            }

            Repeater {
                model: WindowRules.rules

                delegate: StyledRect {
                    id: row
                    required property var modelData
                    readonly property bool open: root.editing === modelData.id
                    variant: "pane"
                    Layout.fillWidth: true
                    implicitHeight: body.implicitHeight + 24
                    radius: Styling.radius(0)

                    ColumnLayout {
                        id: body
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            RuleCheck {
                                checked: row.modelData.enabled
                                onToggled: checked => WindowRules.setEnabled(row.modelData.id, checked)
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                opacity: row.modelData.enabled ? 1 : 0.5
                                Text {
                                    Layout.fillWidth: true
                                    text: row.modelData.class + " · " + (row.modelData.title === "*" ? "every window" : row.modelData.title)
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(0)
                                    color: Colors.overBackground
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: Rules.summary(row.modelData)
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(-2)
                                    color: Colors.overSurfaceVariant
                                }
                            }

                            Repeater {
                                model: [
                                    { icon: Icons.edit, color: Colors.overBackground, run: () => root.editing = row.open ? "" : row.modelData.id },
                                    { icon: Icons.trash, color: Colors.error, run: () => WindowRules.remove(row.modelData.id) }
                                ]
                                delegate: Text {
                                    required property var modelData
                                    text: modelData.icon
                                    font.family: Icons.font
                                    font.pixelSize: 18
                                    color: modelData.color
                                    MouseArea {
                                        anchors { fill: parent; margins: -6 }
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: parent.modelData.run()
                                    }
                                }
                            }
                        }

                        Loader {
                            Layout.fillWidth: true
                            active: row.open
                            visible: active
                            sourceComponent: RuleEditor {
                                existing: true
                                Component.onCompleted: draft = Object.assign({}, row.modelData)
                                onSaved: rule => { if (WindowRules.save(rule)) root.editing = ""; }
                                onForgotten: WindowRules.remove(row.modelData.id)
                                onCancelled: root.editing = ""
                            }
                        }
                    }
                }
            }
        }
    }
}
