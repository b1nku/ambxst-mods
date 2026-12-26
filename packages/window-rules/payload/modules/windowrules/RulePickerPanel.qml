pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.theme
import qs.modules.components
import qs.config
import "rules.js" as Rules

// Pick mode on one monitor: outline the window under the pointer, then edit
// its rule in a card beside it.
PanelWindow {
    id: panel

    required property RuleWindows source
    property bool active: false
    property var picked: null
    property var hovered: null
    property point pointer: Qt.point(-9999, -9999)

    // QT_SCALE_FACTOR makes Qt's pixels differ from Hyprland's: windows are
    // drawn in Hyprland's units and scaled to fit.
    readonly property var area: source.monitors[screen?.name] ?? { x: 0, y: 0, w: width, h: height }
    readonly property real ratio: area.w > 0 ? width / area.w : 1
    readonly property var windows: source.windows
        .map(w => Object.assign({}, w, { x: w.x - area.x, y: w.y - area.y }))
        .filter(w => w.x < area.w && w.y < area.h && w.x + w.w > 0 && w.y + w.h > 0)
    readonly property bool nothing: source.ready && source.windows.length === 0

    function windowAt(p) {
        for (let i = windows.length - 1; i >= 0; i--) {
            const w = windows[i];
            if (p.x >= w.x && p.y >= w.y && p.x < w.x + w.w && p.y < w.y + w.h)
                return w;
        }
        return null;
    }

    function track() { hovered = picked ? null : windowAt(pointer); }

    function pick(w) {
        const rule = Rules.findFor(WindowRules.rules, w.class, w.title);
        editor.existing = rule !== null;
        editor.titleBefore = "";
        editor.target = w;
        editor.draft = rule ? Object.assign({}, rule) : Rules.draftFor(w, WindowRules.rules);
        picked = w;
        track();
    }

    onWindowsChanged: track()
    onPointerChanged: track()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    // Not "ambxst:...": Ambxst blurs everything behind its own layers, which
    // would hide the windows to pick from. "selection" gets no blur or animation.
    WlrLayershell.namespace: "selection"
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    FocusScope {
        id: scene
        anchors.fill: parent
        focus: true
        opacity: panel.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Keys.onEscapePressed: WindowRules.close()

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.35
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: panel.hovered ? Qt.PointingHandCursor : Qt.ArrowCursor
            onPositionChanged: mouse => panel.pointer = Qt.point(mouse.x / panel.ratio, mouse.y / panel.ratio)
            onExited: panel.pointer = Qt.point(-9999, -9999)
            onClicked: mouse => {
                panel.pointer = Qt.point(mouse.x / panel.ratio, mouse.y / panel.ratio);
                if (mouse.button === Qt.LeftButton && panel.hovered)
                    panel.pick(panel.hovered);
                else
                    WindowRules.close();
            }
        }

        // Window outlines, in Hyprland's units
        Item {
            width: panel.area.w
            height: panel.area.h
            scale: panel.ratio
            transformOrigin: Item.TopLeft

            Repeater {
                model: panel.windows
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool lit: (panel.picked ?? panel.hovered)?.address === modelData.address
                    x: modelData.x - 2
                    y: modelData.y - 2
                    width: modelData.w + 4
                    height: modelData.h + 4
                    radius: panel.source.rounding + 2
                    color: lit ? Qt.alpha(Colors.primary, 0.12) : "transparent"
                    border.width: lit ? 3 : 1
                    border.color: lit ? Colors.primary : Qt.alpha(Colors.primary, 0.45)
                }
            }
        }

        // Tooltip at the pointer
        StyledRect {
            id: tip
            readonly property var win: panel.hovered
            variant: "popup"
            visible: win !== null
            width: Math.min(360, tipText.implicitWidth + 24)
            height: tipText.implicitHeight + 16
            radius: Styling.radius(-2)
            x: Math.max(8, Math.min(panel.width - width - 8, panel.pointer.x * panel.ratio + 16))
            y: Math.max(8, Math.min(panel.height - height - 8, panel.pointer.y * panel.ratio + 20))

            Text {
                id: tipText
                anchors.centerIn: parent
                width: Math.min(implicitWidth, 336)
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(-2)
                color: Colors.overBackground
                text: {
                    const w = tip.win;
                    if (!w)
                        return "";
                    const rule = Rules.findFor(WindowRules.rules, w.class, w.title);
                    return `${w.class} · ${w.title}\n${w.w} × ${w.h} at ${w.relX}, ${w.relY} · workspace ${w.workspace}`
                        + (rule ? "\nHas a rule" + (rule.enabled ? "" : " (off)") : "");
                }
            }
        }

        // The card, beside the window where there is room
        StyledRect {
            id: card
            variant: "popup"
            visible: panel.picked !== null
            width: 330
            height: editor.implicitHeight + 32
            radius: Styling.radius(4)
            readonly property var win: panel.picked ?? { x: 0, y: 0, w: 0, h: 0 }
            readonly property real leftOf: win.x * panel.ratio - width - 14
            readonly property real rightOf: (win.x + win.w) * panel.ratio + 14
            x: rightOf + width + 12 <= panel.width ? rightOf : leftOf >= 12 ? leftOf : (panel.width - width) / 2
            y: Math.max(12, Math.min(panel.height - height - 12, win.y * panel.ratio))

            MouseArea { anchors.fill: parent }  // clicks on the card stay on it

            RuleEditor {
                id: editor
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
                onSaved: rule => { if (WindowRules.save(rule)) WindowRules.close(); }
                onForgotten: { WindowRules.remove(draft.id); WindowRules.close(); }
                onCancelled: WindowRules.close()
            }
        }

        StyledRect {
            variant: "popup"
            visible: panel.picked === null
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 40 }
            width: hint.implicitWidth + 32
            height: hint.implicitHeight + 18
            radius: Styling.radius(0)
            Text {
                id: hint
                anchors.centerIn: parent
                text: panel.nothing ? "No floating windows here" : "Click a floating window to save a rule for it · Esc to leave"
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(-1)
                color: Colors.overBackground
            }
        }
    }
}
