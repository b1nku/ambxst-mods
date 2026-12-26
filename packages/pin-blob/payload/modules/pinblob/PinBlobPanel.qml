import QtQuick
import Quickshell
import Quickshell.Wayland

// Full-screen overlay for one monitor. Takes the mouse only while `active`.
PanelWindow {
    id: panel

    property bool active: false
    required property FloatingWindows source
    property alias surfaceColor: canvas.surfaceColor
    property alias accentColor: canvas.accentColor
    property alias accentTextColor: canvas.accentTextColor
    property alias iconFont: canvas.iconFont

    signal dismissed

    // QT_SCALE_FACTOR makes Qt's pixels differ from Hyprland's. Lay the canvas
    // out in Hyprland's units and scale it to fit, so both always line up.
    readonly property var area: source.monitors[screen?.name] ?? { x: 0, y: 0, w: width, h: height }

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambxst:pinblob"
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Let clicks through at once while the blob sinks back into the border.
    mask: active ? null : nothing
    Region { id: nothing }

    PinBlobCanvas {
        id: canvas
        width: panel.area.w
        height: panel.area.h
        scale: panel.width / width
        transformOrigin: Item.TopLeft
        focus: true
        Keys.onEscapePressed: panel.dismissed()
        active: panel.active
        rounding: panel.source.rounding
        windows: panel.source.windows
            .map(w => Object.assign({}, w, { x: w.x - panel.area.x, y: w.y - panel.area.y }))
            .filter(w => w.x < panel.area.w && w.y < panel.area.h && w.x + w.w > 0 && w.y + w.h > 0)
        onPinRequested: address => panel.source.togglePin(address)
        onDismissed: panel.dismissed()
    }
}
