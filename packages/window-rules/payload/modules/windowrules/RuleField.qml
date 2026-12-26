import QtQuick
import qs.modules.theme
import qs.modules.components
import qs.config

StyledRect {
    id: root

    property string value: ""
    property bool number: false
    property bool bad: false
    signal edited(string value)

    variant: input.activeFocus ? "focus" : "common"
    implicitWidth: 62
    implicitHeight: 28
    radius: Styling.radius(-6)
    opacity: enabled ? 1 : 0.4

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: root.number ? TextInput.AlignHCenter : TextInput.AlignLeft
        font.family: Config.theme.font
        font.pixelSize: Styling.fontSize(-1)
        color: root.bad ? Colors.error : Colors.overBackground
        selectByMouse: true
        activeFocusOnTab: true
        clip: true
        validator: root.number ? digits : null
        onTextEdited: root.edited(text)
    }

    IntValidator { id: digits; bottom: -20000; top: 20000 }

    onValueChanged: if (input.text !== value) input.text = value
    Component.onCompleted: input.text = value
}
