pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.modules.theme
import qs.modules.components
import qs.config
import "rules.js" as Rules

// Edits one rule. Used by the picker's card and by the settings section.
ColumnLayout {
    id: root

    property var draft: ({})
    property bool existing: false
    property var target: null   // the picked window, when there is one
    readonly property bool valid: Rules.normalize(draft) !== null
    readonly property bool fits: !target || Rules.matches(draft, target.class, target.title)

    signal saved(var rule)
    signal forgotten
    signal cancelled

    property string titleBefore: ""

    function set(changes) { draft = Object.assign({}, draft, changes); }

    spacing: 8

    component Label: Text {
        font.family: Config.theme.font
        font.pixelSize: Styling.fontSize(-1)
        color: Colors.overBackground
        elide: Text.ElideRight
    }

    component Note: Text {
        Layout.fillWidth: true
        font.family: Config.theme.font
        font.pixelSize: Styling.fontSize(-3)
        color: Colors.overSurfaceVariant
        wrapMode: Text.Wrap
    }

    component Line: RowLayout {
        id: line
        property alias label: text.text
        property bool checked: false
        property bool available: true
        signal toggled(bool checked)
        Layout.fillWidth: true
        spacing: 8

        RuleCheck {
            checked: line.checked
            enabled: line.available
            onToggled: checked => line.toggled(checked)
        }
        Label {
            id: text
            Layout.fillWidth: true
            opacity: line.available ? 1 : 0.5
        }
    }

    component ActionButton: StyledRect {
        id: button
        property string text: ""
        signal clicked
        variant: "common"
        implicitWidth: caption.implicitWidth + 26
        implicitHeight: 32
        radius: Styling.radius(-4)
        opacity: enabled ? 1 : 0.4

        Text {
            id: caption
            anchors.centerIn: parent
            text: button.text
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(-1)
            color: button.variant === "common" ? Colors.overBackground : Styling.srItem(button.variant)
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    Label {
        Layout.fillWidth: true
        text: root.draft.class ?? ""
        font.pixelSize: Styling.fontSize(1)
        font.weight: Font.Medium
    }

    // Which windows
    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Label { text: "Title" }
        RuleField {
            Layout.fillWidth: true
            enabled: root.draft.title !== "*"
            value: root.draft.title ?? ""
            bad: !root.fits || value === ""
            onEdited: value => root.set({ title: value })
        }
    }
    Note {
        text: root.fits ? "Use * for a part that changes, like * - Editor" : "This title does not match the window you picked"
        color: root.fits ? Colors.overSurfaceVariant : Colors.error
    }
    Line {
        label: "Ignore counts, like (1)"
        available: root.draft.title !== "*"
        checked: !!root.draft.ignoreCount
        onToggled: checked => root.set({ ignoreCount: checked })
    }
    Line {
        label: "Every window of this app"
        checked: root.draft.title === "*"
        onToggled: checked => {
            if (checked)
                root.titleBefore = root.draft.title;
            root.set({ title: checked ? "*" : root.titleBefore || (root.target ? Rules.suggestTitle(root.target.title) : "") });
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Colors.outlineVariant
        opacity: 0.5
    }

    // What to keep
    Note { text: "Opens floating, and also with:" }
    Line {
        label: "Size"
        checked: !!root.draft.keepSize
        onToggled: checked => root.set({ keepSize: checked })
        RuleField { number: true; enabled: !!root.draft.keepSize; value: String(root.draft.w ?? ""); onEdited: value => root.set({ w: value === "" ? "x" : value }) }
        Label { text: "×" }
        RuleField { number: true; enabled: !!root.draft.keepSize; value: String(root.draft.h ?? ""); onEdited: value => root.set({ h: value === "" ? "x" : value }) }
    }
    Line {
        label: "Position"
        checked: !!root.draft.keepPosition
        onToggled: checked => root.set({ keepPosition: checked })
        RuleField { number: true; enabled: !!root.draft.keepPosition; value: String(root.draft.x ?? ""); onEdited: value => root.set({ x: value === "" ? "x" : value }) }
        Label { text: "," }
        RuleField { number: true; enabled: !!root.draft.keepPosition; value: String(root.draft.y ?? ""); onEdited: value => root.set({ y: value === "" ? "x" : value }) }
    }
    Line {
        label: "Workspace"
        available: !root.draft.pinned
        checked: !!root.draft.keepWorkspace && !root.draft.pinned
        onToggled: checked => root.set({ keepWorkspace: checked })
        RuleField { implicitWidth: 134; enabled: !!root.draft.keepWorkspace && !root.draft.pinned; value: root.draft.workspace ?? ""; onEdited: value => root.set({ workspace: value }) }
    }
    Line {
        label: "Pinned, on every workspace"
        checked: !!root.draft.pinned
        onToggled: checked => root.set({ pinned: checked })
    }

    Note {
        visible: WindowRules.error !== ""
        text: WindowRules.error
        color: Colors.error
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 8
        ActionButton { visible: root.existing; text: "Forget"; variant: "error"; onClicked: root.forgotten() }
        Item { Layout.fillWidth: true }
        ActionButton { text: "Cancel"; onClicked: root.cancelled() }
        ActionButton { text: "Save"; variant: "primary"; enabled: root.valid && WindowRules.loaded; onClicked: root.saved(root.draft) }
    }
}
