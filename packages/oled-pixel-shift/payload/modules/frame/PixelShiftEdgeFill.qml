import QtQuick
import qs.modules.components
import qs.config

// OLED pixel shift: when the frame is shifted away from a screen edge, this
// covers the uncovered sliver in the frame's own colour, so the frame never
// shows a gap. It sits outside the shifted layers and does not move itself.
Item {
    id: root

    property real shiftX: 0
    property real shiftY: 0

    readonly property real leftFill: Math.max(0, root.shiftX)
    readonly property real rightFill: Math.max(0, -root.shiftX)
    readonly property real topFill: Math.max(0, root.shiftY)
    readonly property real bottomFill: Math.max(0, -root.shiftY)

    visible: (Config.bar?.frameEnabled ?? false) && (root.shiftX !== 0 || root.shiftY !== 0)

    component EdgeFill: StyledRect {
        variant: "bg"
        radius: 0
        enableBorder: false
        animateRadius: false
        visible: width > 0 && height > 0
    }

    // Left and right run the full height; top and bottom run between them,
    // so translucent backgrounds never double up in the corners.
    EdgeFill {
        x: 0
        y: 0
        width: root.leftFill
        height: root.height
    }

    EdgeFill {
        x: root.width - root.rightFill
        y: 0
        width: root.rightFill
        height: root.height
    }

    EdgeFill {
        x: root.leftFill
        y: 0
        width: root.width - root.leftFill - root.rightFill
        height: root.topFill
    }

    EdgeFill {
        x: root.leftFill
        y: root.height - root.bottomFill
        width: root.width - root.leftFill - root.rightFill
        height: root.bottomFill
    }
}
