import QtQuick
import "geometry.js" as Geometry

// Everything drawn on one screen while pin mode is on. Knows nothing about
// Hyprland or Ambxst: feed it windows (bottom to top, coordinates local to
// this item) and it asks for pins through pinRequested.
Item {
    id: root

    property bool active: false
    property var windows: []   // [{ address, x, y, w, h, pinned }]
    property real rounding: 20
    property color surfaceColor: "#2e2e2e"
    property color accentColor: "#a2a130"
    property color accentTextColor: "#2e2d08"
    property string iconFont: "Phosphor-Bold"
    property string pinGlyph: "\ue3e2"
    property string unpinGlyph: "\ue3e4"
    property real range: 64    // how close to a border the pointer has to be

    signal pinRequested(string address)
    signal dismissed

    // Pointer state; the MouseArea writes it, tests can too.
    property point pointer: Qt.point(-9999, -9999)
    property bool pressed: false
    property string activeAddress: ""
    property real pointerS: 0
    property real pull: 0

    function track() {
        let best = null;
        for (let i = 0; active && i < windows.length; i++) {
            const w = windows[i];
            const hit = Geometry.project(pointer.x - w.x, pointer.y - w.y, w.w, w.h, rounding);
            if (hit.dist > range || (best && hit.dist >= best.hit.dist))
                continue;
            // Skip borders hidden under a window that is stacked higher.
            const bx = w.x + hit.x, by = w.y + hit.y;
            if (windows.slice(i + 1).some(o => bx > o.x && bx < o.x + o.w && by > o.y && by < o.y + o.h))
                continue;
            best = { hit: hit, address: w.address };
        }
        if (best) {
            pointerS = best.hit.s;
            // Full size within 26 px, so the blob holds still under the pointer.
            const t = Math.min(1, (range - best.hit.dist) / (range - 26));
            pull = t * t * (3 - 2 * t);
        } else {
            pull = 0;
        }
        activeAddress = best ? best.address : "";
    }

    function press() {
        track();
        pressed = activeAddress !== "" && pull > 0.6;
        return pressed;
    }

    function release() {
        if (!pressed)
            return;
        pressed = false;
        for (let i = 0; i < blobs.count; i++) {
            const item = blobs.itemAt(i);
            if (item.address === activeAddress)
                item.kick();
        }
        pinRequested(activeAddress);
        dismissed();   // one click, then out of the way
    }

    // Update rows in place, so a refresh never restarts a blob's motion.
    function sync() {
        for (let i = model.count - 1; i >= 0; i--)
            if (!windows.some(w => w.address === model.get(i).address))
                model.remove(i);
        for (const w of windows) {
            const row = { address: w.address, wx: w.x, wy: w.y, ww: w.w, wh: w.h, pinned: w.pinned };
            let at = -1;
            for (let i = 0; i < model.count; i++)
                if (model.get(i).address === w.address)
                    at = i;
            if (at < 0)
                model.append(row);
            else
                model.set(at, row);
        }
        track();
    }

    onWindowsChanged: sync()
    onPointerChanged: if (!pressed) track()
    onActiveChanged: track()

    ListModel { id: model }

    Repeater {
        id: blobs
        model: model
        delegate: PinBlob { canvas: root }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.active
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.pull > 0.6 ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPositionChanged: mouse => root.pointer = Qt.point(mouse.x, mouse.y)
        onEntered: root.pointer = Qt.point(mouseX, mouseY)
        onExited: root.pointer = Qt.point(-9999, -9999)
        onPressed: mouse => {
            root.pointer = Qt.point(mouse.x, mouse.y);
            if (mouse.button === Qt.RightButton || !root.press())
                root.dismissed();
        }
        onReleased: root.release()
        onCanceled: root.pressed = false
    }
}
