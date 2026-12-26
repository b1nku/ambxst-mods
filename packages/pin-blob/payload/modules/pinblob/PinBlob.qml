import QtQuick
import "geometry.js" as Geometry

// One window's blob. Covers the window plus a margin; the shader only paints
// what leaves the window's outline.
Item {
    id: blob

    required property string address
    required property real wx
    required property real wy
    required property real ww
    required property real wh
    required property bool pinned

    property var canvas
    readonly property bool active: canvas.activeAddress === address
    readonly property real pad: 64
    readonly property real perimeter: Geometry.perimeter(ww, wh, canvas.rounding)

    // Spring state: position along the outline, and how far the blob is out.
    property real s: Math.max(0, ww / 2 - canvas.rounding)
    property real sVelocity: 0
    property real swell: 0
    property real swellVelocity: 0
    property real targetS: s
    readonly property real targetSwell: {
        if (!canvas.active)
            return 0;
        const idle = pinned ? 0.42 : 0;
        if (!active)
            return idle;
        return canvas.pressed ? 0.5 : Math.max(idle, canvas.pull);
    }
    property real fill: pinned ? 1 : 0
    Behavior on fill { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    readonly property var anchor: Geometry.pointAt(s, ww, wh, canvas.rounding)
    readonly property real out: Math.max(0, swell)
    // No room between the window and the screen edge: press inwards instead.
    readonly property bool inward: {
        const reach = 36;
        const tx = wx + anchor.x + anchor.nx * reach, ty = wy + anchor.y + anchor.ny * reach;
        return tx < 0 || ty < 0 || tx > canvas.width || ty > canvas.height;
    }
    readonly property real side: inward ? -1 : 1
    readonly property real blobRadius: 21
    readonly property real centerOffset: side * (30 * out - blobRadius)
    readonly property point center: Qt.point(anchor.x + anchor.nx * centerOffset, anchor.y + anchor.ny * centerOffset)

    function kick() { swellVelocity += 7; }

    x: wx
    y: wy
    width: ww
    height: wh

    onActiveChanged: if (active && swell < 0.05) { s = canvas.pointerS; sVelocity = 0; }

    FrameAnimation {
        running: blob.canvas.active || blob.swell > 0.001
        onTriggered: {
            if (blob.active)
                blob.targetS = blob.canvas.pointerS;
            // Small fixed steps keep the springs stable when a frame is late.
            const steps = Math.max(1, Math.ceil(Math.min(frameTime, 0.05) / 0.004));
            const dt = Math.min(frameTime, 0.05) / steps;
            let s = blob.s, sv = blob.sVelocity, h = blob.swell, hv = blob.swellVelocity;
            for (let i = 0; i < steps; i++) {
                sv += (Geometry.delta(s, blob.targetS, blob.perimeter) * 420 - sv * 32) * dt;
                s += sv * dt;
                hv += ((blob.targetSwell - h) * 380 - hv * 23) * dt;
                h += hv * dt;
            }
            blob.s = Geometry.wrap(s, blob.perimeter);
            blob.sVelocity = sv;
            blob.swell = (blob.targetSwell === 0 && Math.abs(h) < 0.002 && Math.abs(hv) < 0.02) ? 0 : h;
            blob.swellVelocity = hv;
        }
    }

    ShaderEffect {
        x: -blob.pad
        y: -blob.pad
        width: blob.ww + 2 * blob.pad
        height: blob.wh + 2 * blob.pad
        visible: blob.out > 0.01
        blending: true

        property real cornerRadius: blob.canvas.rounding
        property real blobRadius: blob.blobRadius
        property real melt: 46 * Math.min(1, blob.out)
        property real inward: blob.inward ? 1 : 0
        property real fillMix: blob.fill
        property size itemSize: Qt.size(width, height)
        property point blobCenter: Qt.point(blob.center.x + blob.pad, blob.center.y + blob.pad)
        property vector4d windowRect: Qt.vector4d(blob.pad, blob.pad, blob.ww, blob.wh)
        property color surfaceColor: blob.canvas.surfaceColor
        property color accentColor: blob.canvas.accentColor

        fragmentShader: Qt.resolvedUrl("pin_blob.frag.qsb")
    }

    Text {
        x: blob.center.x + blob.anchor.nx * blob.side * 3 - width / 2
        y: blob.center.y + blob.anchor.ny * blob.side * 3 - height / 2
        text: blob.pinned && blob.active ? blob.canvas.unpinGlyph : blob.canvas.pinGlyph
        font.family: blob.canvas.iconFont
        font.pixelSize: 18
        color: blob.pinned ? blob.canvas.accentTextColor : blob.canvas.accentColor
        opacity: Math.max(0, Math.min(1, (blob.out - 0.55) / 0.35))
        scale: 0.6 + 0.4 * Math.min(1.15, blob.out)
        visible: opacity > 0
    }
}
