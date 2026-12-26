// Visual check with a scripted pointer. Saves frames to the folder given last on the command line.
import QtQuick
import QtQuick.Window
import "../payload/modules/batteryvial"

Window {
    id: win
    width: 260; height: 600; visible: true; color: "#5b6b73"
    property string out: Qt.application.arguments[Qt.application.arguments.length - 1]
    Item {
        id: scene
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: "#5b6b73" }
        Rectangle { anchors.right: parent.right; width: 7; height: parent.height; color: "black" }
        BatteryVial { id: vial; anchors.fill: parent; edge: 7; active: true }
    }
    property int step: 0
    readonly property var script: [
        ["1-far", () => { vial.pointer = Qt.point(20, 300); vial.level = 73; }],
        ["2-near", () => vial.pointer = Qt.point(130, 300)],
        ["3-out", () => vial.pointer = Qt.point(240, 300)],
        ["4-low", () => { vial.level = 12; vial.liquidColor = "#ffb4ab"; }],
        ["5-released", () => vial.active = false]
    ]
    function next() {
        if (step < script.length)
            script[step++][1]();
        else
            Qt.quit();
    }
    Timer {
        interval: 1100; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            if (win.step === 0)
                return win.next();
            const name = win.script[win.step - 1][0];
            console.log(name, "target=" + vial.target.toFixed(2), "swell=" + vial.swell.toFixed(3), "settled=" + vial.settled);
            scene.grabToImage(r => { r.saveToFile(win.out + "/" + name + ".png"); win.next(); });
        }
    }
}
