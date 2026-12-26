pragma Singleton
import QtQuick

// Whether pin mode is on. `ambxst run pin-blob` toggles it.
QtObject {
    property bool active: false
    function toggle() { active = !active; }
    function close() { active = false; }
}
