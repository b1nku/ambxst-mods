// Off-screen check: scripted pointer, saves frames to the folder given last on the command line.
import QtQuick
import QtQuick.Window
import "../payload/modules/pinblob"

Window {
    id: win
    width: 900; height: 560; visible: true; color: "#5b6b73"
    property string out: Qt.application.arguments[Qt.application.arguments.length - 1]
    property var wins: [
        { address: "a", x: 60, y: 90, w: 380, h: 260, pinned: false },
        { address: "b", x: 330, y: 220, w: 360, h: 270, pinned: false },
        { address: "c", x: 720, y: 60, w: 178, h: 200, pinned: true }
    ]
    Item {
        id: scene
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: "#5b6b73" }
        Repeater { model: win.wins; Rectangle { required property var modelData; x: modelData.x; y: modelData.y; width: modelData.w; height: modelData.h; radius: 20; color: "#1d2021" } }
        PinBlobCanvas {
            id: canvas
            anchors.fill: parent
            active: true
            windows: win.wins
            onPinRequested: address => win.wins = win.wins.map(w => w.address === address ? Object.assign({}, w, { pinned: !w.pinned }) : w)
        }
    }
    property int step: 0
    readonly property var script: [
        ["1-top", () => canvas.pointer = Qt.point(200, 80)],
        ["2-far", () => canvas.pointer = Qt.point(200, 38)],
        ["3-corner", () => canvas.pointer = Qt.point(60, 88)],
        ["4-covered", () => canvas.pointer = Qt.point(436, 300)],
        ["5-pinned", () => { canvas.pointer = Qt.point(500, 494); canvas.press(); canvas.release(); }],
        ["6-inward", () => canvas.pointer = Qt.point(890, 160)]
    ]
    Timer {
        interval: 900; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            if (win.step === 0)
                return win.next();
            const name = win.script[win.step - 1][0];
            console.log(name, "active=" + canvas.activeAddress, "pull=" + canvas.pull.toFixed(2), "pinned=" + win.wins.filter(w => w.pinned).map(w => w.address));
            // Move on only once the frame is saved.
            scene.grabToImage(r => { r.saveToFile(win.out + "/" + name + ".png"); win.next(); });
        }
    }
    function next() {
        if (step < script.length)
            script[step++][1]();
        else
            Qt.quit();
    }
}
