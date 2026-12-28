pragma ComponentBehavior: Bound

import QtQuick
import qs.modules.theme
import qs.modules.components
import qs.config
import "tape.js" as Tape

/** Two views side by side: the deck, and the drawer it slides over to. */
Item {
    id: root

    readonly property bool animate: Config.animDuration > 0
    readonly property int panTime: animate ? 520 : 0
    readonly property int dropTime: animate ? 520 : 0
    readonly property int liftTime: animate ? 340 : 0
    readonly property int doorTime: animate ? 380 : 0

    property bool browsing: true
    /** The tape you can see in the deck. */
    property int shown: -1
    property bool tapeIn: false
    property bool doorShut: false
    property int winding: 0
    property real progress: 0
    property string note: ""

    readonly property var track: TapesState.tracks[shown] ?? null
    readonly property bool loaded: TapesState.index >= 0

    clip: true
    focus: visible

    // --- What the deck does, one step at a time. A new move replaces the old one. ---
    Timer {
        id: step
        property var next
        onTriggered: next()
    }
    function after(ms, next) {
        step.stop();
        step.next = next;
        step.interval = Math.max(1, ms);
        step.start();
    }
    readonly property bool moving: step.running

    function insert(i, done) {
        shown = i;
        after(30, () => {
            tapeIn = true;
            after(dropTime, () => {
                doorShut = true;
                after(doorTime, () => done?.());
            });
        });
    }
    function takeOut(next) {
        doorShut = false;
        after(tapeIn ? doorTime : 0, () => {
            tapeIn = false;
            after(liftTime, next);
        });
    }
    /** Choose a tape: slide to the deck, drop it in, shut the door, play. */
    function pick(i) {
        if (TapesState.tracks[i]?.bad)
            return say("That file can't be played.");
        const sliding = browsing;
        browsing = false;
        if (i === shown)
            return;
        if (TapesState.playing)
            TapesState.send({ cmd: "play", on: false });
        const go = () => insert(i, () => TapesState.send({ cmd: "load", index: i }));
        if (sliding) {
            // Nobody sees the old tape leave, so swap it during the slide.
            after(panTime * 0.5, () => {
                doorShut = false;
                tapeIn = false;
                after(Math.max(panTime * 0.5, liftTime), go);
            });
        } else {
            takeOut(go);
        }
    }

    /** Show what the player already has in the deck, without the ceremony. */
    function catchUp() {
        step.stop();
        shown = TapesState.index;
        tapeIn = doorShut = shown >= 0;
        browsing = shown < 0;
    }
    property bool fresh: true

    Connections {
        target: TapesState
        function onStocked() {
            root.shown = -1;
            root.catchUp();
            root.fresh = true;
        }
        function onReported() {
            if (root.fresh) {
                root.fresh = false;
                root.catchUp();
            } else if (!root.moving && TapesState.index >= 0 && TapesState.index !== root.shown) {
                // The next tape came up by itself, or from the window.
                if (root.browsing) {
                    root.shown = TapesState.index;
                    root.tapeIn = root.doorShut = true;
                } else {
                    root.takeOut(() => root.insert(TapesState.index));
                }
            }
            root.refresh();
        }
        function onProblem(text) {
            root.say(text);
        }
    }

    Component.onCompleted: {
        TapesState.wanted = visible;
        if (TapesState.connected) {
            fresh = false;
            catchUp();
            refresh();
        }
    }
    Component.onDestruction: TapesState.wanted = false
    onVisibleChanged: {
        TapesState.wanted = visible;
        unwind();
        if (visible)
            forceActiveFocus();
    }

    function refresh() {
        progress = TapesState.seconds > 0 && shown === TapesState.index ? TapesState.now() / TapesState.seconds : 0;
    }
    Timer {
        interval: 250
        repeat: true
        running: root.visible && TapesState.playing
        onTriggered: root.refresh()
    }

    function say(text, ms) {
        note = text;
        noteTimer.interval = ms ?? 4000;
        noteTimer.restart();
    }
    Timer {
        id: noteTimer
        onTriggered: root.note = ""
    }

    function toggle() {
        if (loaded)
            TapesState.send({ cmd: "play", on: !TapesState.playing });
    }
    function seek(to) {
        if (!loaded)
            return;
        TapesState.position = Math.max(0, Math.min(TapesState.seconds, to));
        TapesState.stamp = Date.now();
        TapesState.send({ cmd: "seek", to: TapesState.position });
        refresh();
    }
    /** Hold to wind, faster the longer it is held. */
    function wind(direction) {
        if (!loaded)
            return;
        winding = direction;
        winder.size = 3;
        winder.go();
        winder.start();
    }
    function unwind() {
        winder.stop();
        winding = 0;
    }
    Timer {
        id: winder
        property real size: 3
        interval: 130
        repeat: true
        function go() {
            root.seek(TapesState.now() + root.winding * size);
            root.say(Tape.time(TapesState.position) + " / " + Tape.time(TapesState.seconds), 900);
            size = Math.min(20, size * 1.12);
        }
        onTriggered: go()
    }

    Keys.onPressed: event => {
        event.accepted = true;
        if (event.key === Qt.Key_Space)
            toggle();
        else if (event.key === Qt.Key_Left && !browsing)
            seek(TapesState.now() - 5);
        else if (event.key === Qt.Key_Right && !browsing)
            seek(TapesState.now() + 5);
        else if (event.key === Qt.Key_Up && !browsing)
            TapesState.send({ cmd: "back" });
        else if (event.key === Qt.Key_Down && !browsing)
            TapesState.send({ cmd: "next" });
        else
            event.accepted = false;
    }

    Item {
        id: pages
        width: root.width * 2
        height: root.height
        x: root.browsing ? -root.width : 0
        // Slide only once the tab is up, not while it is being built.
        Behavior on x {
            enabled: root.animate && !root.fresh
            NumberAnimation {
                duration: root.panTime
                easing.type: Easing.InOutCubic
            }
        }

        // --- The deck ---
        Item {
            id: deck
            width: root.width
            height: root.height
            enabled: !root.browsing

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                property real sum: 0
                onWheel: event => {
                    sum += event.angleDelta.y;
                    if (Math.abs(sum) < 60)
                        return;
                    const v = Math.max(0, Math.min(1, TapesState.volume + (sum > 0 ? 0.04 : -0.04)));
                    sum = 0;
                    TapesState.volume = v;
                    TapesState.send({ cmd: "volume", value: v });
                    root.say("Volume " + Math.round(v * 100), 900);
                }
            }

            Item {
                id: bay
                // As large as fits above the keys, with room for the frame.
                readonly property real space: parent.height - keys.height - 12
                width: Math.floor(Math.min(parent.width - 84, (space - 16) * 652 / 422))
                height: width * 422 / 652
                anchors.horizontalCenter: parent.horizontalCenter
                y: (space - height) / 2

                // The empty deck and its spindles
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -6
                    radius: 14
                    color: Colors.surface
                    border.width: 2
                    border.color: Colors.surfaceBright
                }
                Repeater {
                    model: [186, 454]
                    Rectangle {
                        required property int modelData
                        width: 34 * bay.width / 652
                        height: width
                        radius: width / 2
                        x: modelData * bay.width / 652 - width / 2
                        y: 212 * bay.width / 652 - width / 2
                        color: Colors.outline
                    }
                }

                TapesCassette {
                    width: parent.width
                    visible: root.track !== null && y > -bay.y - height
                    track: root.track
                    progress: root.progress
                    speed: root.winding ? root.winding * 9 : TapesState.playing && root.shown === TapesState.index ? 1 : 0
                    y: root.tapeIn ? 0 : -bay.y - height - 12
                    Behavior on y {
                        enabled: root.animate && !root.fresh
                        NumberAnimation {
                            duration: root.tapeIn ? root.dropTime : root.liftTime
                            easing.type: root.tapeIn ? Easing.OutBack : Easing.InCubic
                            easing.overshoot: 0.7
                        }
                    }
                }

                // A clear door, hinged along the bottom
                Rectangle {
                    id: door
                    anchors.fill: parent
                    anchors.margins: -6
                    radius: 14
                    color: "#14ffffff"
                    border.width: 2
                    border.color: Qt.alpha(TapesState.label, 0.55)
                    opacity: root.doorShut ? 1 : 0.25
                    Behavior on opacity {
                        enabled: root.animate && !root.fresh
                        NumberAnimation {
                            duration: root.doorTime
                        }
                    }
                    transform: Rotation {
                        origin.x: door.width / 2
                        origin.y: door.height
                        axis {
                            x: 1
                            y: 0
                            z: 0
                        }
                        angle: root.doorShut ? 0 : -86
                        Behavior on angle {
                            enabled: root.animate && !root.fresh
                            NumberAnimation {
                                duration: root.doorTime
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        sourceSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)
                        source: Tape.glare()
                    }
                }
            }

            Row {
                id: keys
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                spacing: 8
                Repeater {
                    model: [
                        { icon: Icons.rewind, flip: false, hold: -1 },
                        { icon: "", flip: false, hold: 0, main: true },
                        { icon: Icons.stop, flip: false, hold: 0 },
                        { icon: Icons.rewind, flip: true, hold: 1 }
                    ]
                    StyledRect {
                        id: key
                        required property var modelData
                        readonly property bool main: modelData.main ?? false
                        width: 64
                        height: 38
                        radius: Styling.radius(-4)
                        variant: main ? "primary" : keyArea.containsMouse ? "focus" : "common"
                        opacity: root.loaded ? 1 : 0.45
                        scale: keyArea.pressed ? 0.93 : 1
                        Behavior on scale {
                            enabled: root.animate
                            NumberAnimation {
                                duration: 80
                            }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: key.main ? (TapesState.playing ? Icons.pause : Icons.play) : key.modelData.icon
                            font.family: Icons.font
                            font.pixelSize: 18
                            color: Styling.srItem(key.variant)
                            transform: Scale {
                                origin.x: key.modelData.flip ? 9 : 0
                                xScale: key.modelData.flip ? -1 : 1
                            }
                        }
                        MouseArea {
                            id: keyArea
                            anchors.fill: parent
                            enabled: root.loaded
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPressed: if (key.modelData.hold) root.wind(key.modelData.hold)
                            onReleased: root.unwind()
                            onCanceled: root.unwind()
                            onClicked: {
                                if (key.main)
                                    root.toggle();
                                else if (!key.modelData.hold)
                                    TapesState.send({ cmd: "stop" });
                            }
                        }
                    }
                }
            }
        }

        // --- The drawer ---
        TapesDrawer {
            x: root.width + (root.shown >= 0 ? 32 : 0)
            width: root.width - (root.shown >= 0 ? 32 : 0)
            height: root.height
            enabled: root.browsing
            shown: root.shown
            onPicked: index => root.pick(index)
        }

        component Arrow: StyledRect {
            id: arrow
            property string icon
            signal clicked
            width: 26
            height: 72
            radius: Styling.radius(-6)
            anchors.verticalCenter: parent.verticalCenter
            variant: arrowArea.containsMouse ? "focus" : "transparent"
            Text {
                anchors.centerIn: parent
                text: arrow.icon
                font.family: Icons.font
                font.pixelSize: 20
                color: Colors.overBackground
            }
            MouseArea {
                id: arrowArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: arrow.clicked()
            }
        }
        Arrow {
            x: root.width - width
            icon: Icons.caretRight
            onClicked: root.browsing = true
        }
        Arrow {
            x: root.width
            visible: root.shown >= 0
            icon: Icons.caretLeft
            onClicked: root.browsing = false
        }
    }

    StyledRect {
        variant: "primary"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 8
        width: Math.min(parent.width - 20, noteText.implicitWidth + 24)
        height: 28
        radius: Styling.radius(-6)
        opacity: root.note ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            enabled: root.animate
            NumberAnimation {
                duration: 150
            }
        }
        Text {
            id: noteText
            anchors.fill: parent
            anchors.margins: 6
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.note
            color: Styling.srItem("primary")
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(-1)
            font.weight: Font.Bold
        }
    }
}
