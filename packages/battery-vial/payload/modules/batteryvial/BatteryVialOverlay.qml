pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.services
import qs.modules.theme
import qs.config

// Ambxst's side: battery level, colours, and a strip at the right edge of each
// screen. The strips only exist while the key is held or the vial is closing.
Scope {
    id: root

    property bool shown: false
    readonly property bool low: !Battery.isPluggedIn && Battery.percentage <= (Config.performance?.batteryLowThreshold ?? 20)

    Connections {
        target: BatteryVialState
        function onHeldChanged() {
            if (!BatteryVialState.held)
                closing.restart();
            else if (Battery.available)
                root.shown = true;
        }
    }

    // Give the vial time to sink back into the edge.
    Timer {
        id: closing
        interval: 700
        onTriggered: if (!BatteryVialState.held) root.shown = false
    }

    Variants {
        model: root.shown ? Quickshell.screens : []

        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData

            anchors.right: true
            implicitWidth: 260
            implicitHeight: 600
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            // Not "ambxst:...": Ambxst blurs what is behind its own layers.
            WlrLayershell.namespace: "selection"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            // Let clicks through as soon as the key is released.
            mask: BatteryVialState.held ? null : nothing
            Region { id: nothing }

            HoverHandler { id: hover }

            BatteryVial {
                anchors.fill: parent
                active: BatteryVialState.held && hover.hovered
                pointer: hover.point.position
                level: Battery.percentage
                edge: {
                    if (!(Config.bar?.frameEnabled ?? false))
                        return 0;
                    const frame = Math.max(0, Math.min(Math.round(Config.bar?.frameThickness ?? 6), 40));
                    const bar = (Config.bar?.containBar ?? false) && Config.bar?.position === "right";
                    return bar ? 2 * frame + 44 : frame;
                }
                fillColor: Config.resolveColorWithOpacity(Config.theme.srBg.gradient[0][0], Config.theme.srBg.opacity)
                liquidColor: root.low ? Colors.error : Colors.primary
                glassColor: Colors.overBackground
            }
        }
    }
}
