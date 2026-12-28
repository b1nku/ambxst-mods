import QtQuick
import qs.modules.theme
import qs.config
import "tape.js" as Tape

/** One cassette with its label. The tape moves from the left reel to the right. */
Item {
    id: root

    required property var track
    /** 0 to 1 through the song */
    property real progress: 0
    /** Turning speed: 1 plays, more winds, negative rewinds, 0 is still. */
    property real speed: 0

    readonly property real k: width / 652
    readonly property var paint: TapesState.paint(track?.path)
    height: width * 422 / 652

    readonly property real hubSize: 34
    readonly property real fullSize: 84
    function pack(share) {
        return Math.sqrt(hubSize * hubSize + (fullSize * fullSize - hubSize * hubSize) * share);
    }
    readonly property real leftPack: pack(1 - progress)
    readonly property real rightPack: pack(progress)

    component Art: Image {
        sourceSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)
        smooth: true
    }

    Art {
        anchors.fill: parent
        source: Tape.body(root.paint)
    }

    // The window, with the tape wound inside it
    Rectangle {
        x: 186 * root.k
        y: 164 * root.k
        width: 268 * root.k
        height: 96 * root.k
        color: root.paint.ink
        clip: true

        Repeater {
            model: [root.leftPack, root.rightPack]
            Rectangle {
                id: pack
                required property real modelData
                required property int index
                readonly property real r: modelData * root.k
                x: (index ? parent.width : 0) - r
                y: parent.height / 2 - r
                width: r * 2
                height: r * 2
                radius: r
                color: "#2a1d14"
                Repeater {
                    model: [0.92, 0.8]
                    Rectangle {
                        required property real modelData
                        anchors.centerIn: parent
                        width: pack.width * modelData
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: Math.max(1, 2 * root.k)
                        border.color: "#18ffffff"
                    }
                }
            }
        }
    }
    Art {
        x: 180 * root.k
        y: 158 * root.k
        width: 280 * root.k
        height: 108 * root.k
        source: Tape.frame(root.paint)
    }

    Repeater {
        id: hubs
        model: [186, 454]
        Art {
            required property int modelData
            x: (modelData - 32) * root.k
            y: (212 - 32) * root.k
            width: 64 * root.k
            height: width
            source: Tape.hub(root.paint)
        }
    }

    FrameAnimation {
        property real rest: 0
        running: root.visible && root.speed !== 0 && Config.animDuration > 0
        onTriggered: {
            // 60 steps a second look smooth on any screen and cost far less at 240 Hz.
            rest += frameTime;
            if (rest < 0.015)
                return;
            const turn = 90 * root.speed * Math.min(rest, 0.1) * 180 / Math.PI;
            rest = 0;
            // A fuller reel turns slower.
            hubs.itemAt(0).rotation = (hubs.itemAt(0).rotation - turn / root.leftPack) % 360;
            hubs.itemAt(1).rotation = (hubs.itemAt(1).rotation - turn / root.rightPack) % 360;
        }
    }

    component Print: Text {
        color: root.paint.ink
        font.family: Config.theme.font
        font.weight: Font.Bold
        elide: Text.ElideRight
        textFormat: Text.PlainText
        verticalAlignment: Text.AlignVCenter
    }
    Print {
        x: 56 * root.k
        y: 38 * root.k
        width: 50 * root.k
        height: 50 * root.k
        horizontalAlignment: Text.AlignHCenter
        text: "A"
        color: root.paint.print
        font.pixelSize: 36 * root.k
    }
    Print {
        x: 120 * root.k
        y: 36 * root.k
        width: 460 * root.k
        height: 42 * root.k
        text: root.track?.title ?? ""
        font.pixelSize: 31 * root.k
    }
    Print {
        x: 120 * root.k
        y: 80 * root.k
        width: 460 * root.k
        height: 36 * root.k
        text: root.track?.artist || root.track?.shelf || ""
        font.pixelSize: 22 * root.k
        font.weight: Font.Medium
    }
    Print {
        x: 56 * root.k
        y: 266 * root.k
        width: 230 * root.k
        height: 32 * root.k
        text: root.track?.album || root.track?.shelf || ""
        font.pixelSize: 18 * root.k
    }
    Print {
        x: 290 * root.k
        y: 266 * root.k
        width: 294 * root.k
        height: 32 * root.k
        horizontalAlignment: Text.AlignRight
        text: [root.track?.format, root.track?.bpm ? Math.round(root.track.bpm) + " BPM" : "", Tape.time(root.track?.seconds)].filter(s => s).join("  ·  ")
        font.pixelSize: 18 * root.k
    }
}
