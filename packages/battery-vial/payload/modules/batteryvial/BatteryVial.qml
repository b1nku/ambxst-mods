import QtQuick

// The bulge and the vial, for the right edge of a screen. Knows nothing about
// Ambxst or batteries: set the pointer, the level and the colours.
Item {
    id: root

    property bool active: false
    property point pointer: Qt.point(-9999, -9999)
    property real level: 50
    property real edge: 0            // thickness of the screen frame
    property color fillColor: "black"
    property color liquidColor: "#a2a130"
    property color glassColor: "#ebdbb2"

    readonly property real vialHeight: 176
    readonly property real vialWidth: vialHeight * 108 / 352
    readonly property size body: Qt.size(vialWidth + 40, vialHeight + 36)
    readonly property real edgeX: width - edge

    // Distance from the pointer to the place the vial comes out.
    readonly property real distance: {
        const dy = Math.max(0, Math.abs(pointer.y - height / 2) - body.height / 2);
        return Math.hypot(Math.max(0, edgeX - pointer.x), dy);
    }
    readonly property real range: 190
    readonly property real target: {
        if (!active)
            return 0;
        // Fully out once the pointer is within the bulge itself.
        const t = Math.max(0, Math.min(1, (range - distance) / (range - body.width)));
        return t * t * (3 - 2 * t);
    }

    property real swell: 0
    property real velocity: 0
    readonly property real out: Math.max(0, swell)
    readonly property bool settled: target === 0 && swell === 0
    readonly property real centerX: edgeX + body.width / 2 + 2 - out * (body.width + 2)

    property real shownLevel: level
    Behavior on shownLevel { NumberAnimation { duration: 600; easing.type: Easing.InOutCubic } }

    FrameAnimation {
        running: !root.settled
        onTriggered: {
            // Small fixed steps keep the spring stable when a frame is late.
            const steps = Math.max(1, Math.ceil(Math.min(frameTime, 0.05) / 0.004));
            const dt = Math.min(frameTime, 0.05) / steps;
            let s = root.swell, v = root.velocity;
            for (let i = 0; i < steps; i++) {
                v += ((root.target - s) * 300 - v * 22) * dt;
                s += v * dt;
            }
            const done = root.target === 0 && Math.abs(s) < 0.002 && Math.abs(v) < 0.02;
            root.velocity = done ? 0 : v;
            root.swell = done ? 0 : s;
        }
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.out > 0.005
        property real edgeX: root.edgeX
        property real melt: 64 * Math.min(1, root.out)
        property real radius: 34
        property size itemSize: Qt.size(width, height)
        // The box runs on past the edge, so its far corners never show.
        readonly property real extra: 80
        property point center: Qt.point(root.centerX + extra, root.height / 2)
        property size halfSize: Qt.size(root.body.width / 2 + extra, root.body.height / 2)
        property color fillColor: root.fillColor
        fragmentShader: Qt.resolvedUrl("bulge.frag.qsb")
    }

    Image {
        id: atlasImage
        source: Qt.resolvedUrl("vial.webp")
        visible: false
        smooth: true
    }

    ShaderEffect {
        width: root.vialWidth
        height: root.vialHeight
        x: root.centerX - width / 2
        y: (root.height - height) / 2
        visible: opacity > 0 && atlasImage.status === Image.Ready
        opacity: Math.max(0, Math.min(1, (root.out - 0.35) / 0.4))
        property var atlas: atlasImage
        property real level: root.shownLevel
        property real glow: 1
        property color liquidColor: root.liquidColor
        property color glassColor: root.glassColor
        fragmentShader: Qt.resolvedUrl("vial.frag.qsb")

        // The slow pulse of the original renders.
        SequentialAnimation on glow {
            running: !root.settled
            loops: Animation.Infinite
            NumberAnimation { from: 0.9; to: 1.15; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.15; to: 0.9; duration: 700; easing.type: Easing.InOutSine }
        }
    }
}
