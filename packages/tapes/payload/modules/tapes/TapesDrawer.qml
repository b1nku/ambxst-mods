pragma ComponentBehavior: Bound

import QtQuick
import qs.modules.theme
import qs.modules.components
import qs.config
import "tape.js" as Tape

/** A drawer of tapes, seen from the spine. The one in the deck stands out. */
Item {
    id: root

    property int shown: -1
    signal picked(int index)

    onShownChanged: if (shown >= 0) grid.positionViewAtIndex(shown, GridView.Contain)

    StyledRect {
        id: header
        variant: "pane"
        width: parent.width
        height: 36
        radius: Styling.radius(-4)

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: buttons.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: TapesState.folder.split("/").pop() || "Tapes"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Styling.srItem("pane")
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(0)
            font.weight: Font.Bold
        }
        Row {
            id: buttons
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Repeater {
                model: [
                    { icon: Icons.repeat, tip: "Repeat this song", on: TapesState.repeat, run: () => TapesState.send({ cmd: "repeat", on: !TapesState.repeat }) },
                    { icon: Icons.folder, tip: "Open a folder", on: false, run: () => TapesState.send({ cmd: "choose" }) },
                    { icon: Icons.popOpen, tip: "Open in a window", on: false, run: () => TapesState.send({ cmd: "window" }) }
                ]
                StyledRect {
                    id: button
                    required property var modelData
                    width: 28
                    height: 28
                    radius: Styling.radius(-8)
                    variant: modelData.on ? "primary" : area.containsMouse ? "focus" : "common"
                    Text {
                        anchors.centerIn: parent
                        text: button.modelData.icon
                        font.family: Icons.font
                        font.pixelSize: 15
                        color: Styling.srItem(button.variant)
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: button.modelData.run()
                    }
                    StyledToolTip {
                        show: area.containsMouse
                        tooltipText: button.modelData.tip
                    }
                }
            }
        }
    }

    GridView {
        id: grid
        anchors.fill: parent
        anchors.topMargin: 44
        clip: true
        readonly property int columns: Math.max(1, Math.floor(width / 330))
        cellWidth: Math.floor(width / columns)
        cellHeight: 50
        boundsBehavior: Flickable.StopAtBounds
        model: TapesState.tracks.length

        delegate: Item {
            id: slot
            required property int index
            readonly property var track: TapesState.tracks[index] ?? null
            readonly property bool current: index === root.shown
            readonly property color text: Styling.srItem(spine.variant)
            width: grid.cellWidth
            height: grid.cellHeight

            StyledRect {
                id: spine
                // Room on the left for the tape to be pulled out.
                x: slot.current ? 2 : area.containsMouse ? 8 : 14
                width: parent.width - 20
                height: 44
                radius: Styling.radius(-12)
                variant: slot.current ? "primary" : area.containsMouse ? "focus" : "common"
                opacity: slot.track?.bad ? 0.5 : 1
                Behavior on x {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutQuart
                    }
                }

                Rectangle {
                    x: 7
                    y: 6
                    width: 13
                    height: parent.height - 12
                    radius: 2
                    color: TapesState.paint(slot.track?.path).shell
                    border.width: 1
                    border.color: TapesState.ink
                }
                Text {
                    id: number
                    x: 27
                    width: 36
                    height: parent.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: String(slot.index + 1).padStart(2, "0")
                    color: slot.text
                    font.family: Config.theme.font
                    font.pixelSize: Styling.fontSize(0)
                    font.weight: Font.Bold
                }
                Repeater {
                    model: [27, 63]
                    Rectangle {
                        required property int modelData
                        x: modelData
                        width: 1
                        height: spine.height
                        color: slot.text
                        opacity: 0.25
                    }
                }
                Column {
                    x: 73
                    width: parent.width - x - length.width - 22
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: slot.track?.title ?? ""
                        color: slot.text
                        font.family: Config.theme.font
                        font.pixelSize: Styling.fontSize(0)
                        font.weight: Font.Bold
                    }
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: slot.track?.artist || slot.track?.shelf || ""
                        color: slot.text
                        opacity: 0.8
                        font.family: Config.theme.font
                        font.pixelSize: Styling.fontSize(-2)
                    }
                }
                Text {
                    id: length
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: slot.track?.bad ? "BAD" : Tape.time(slot.track?.seconds)
                    color: slot.text
                    font.family: Config.theme.font
                    font.pixelSize: Styling.fontSize(-1)
                }
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(slot.index)
            }
        }
    }

    Text {
        anchors.centerIn: grid
        width: parent.width - 40
        visible: grid.count === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: TapesState.missing ? "The Tapes player didn't start. Is it installed?" : TapesState.connected ? "No audio files in here. Press the folder button to open another." : "Starting…"
        color: Colors.overSurfaceVariant
        font.family: Config.theme.font
        font.pixelSize: Styling.fontSize(0)
    }
}
