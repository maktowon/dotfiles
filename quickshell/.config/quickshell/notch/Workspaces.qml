import Quickshell.Hyprland
import QtQuick
import qs
import qs.widgets

// A window of three existing workspace numbers around the current one, clamped
// at the ends (on the first: 1 2 3, on the last: n-2 n-1 n). Click to jump,
// scroll to step.
Row {
    id: root

    readonly property var ids: Hyprland.workspaces.values
        .filter(w => w.id > 0)
        .map(w => w.id)
        .sort((a, b) => a - b)
    readonly property int activeId: Hyprland.focusedWorkspace?.id ?? -1
    readonly property int index: ids.indexOf(activeId)

    // No wrap-around: stepping past either end does nothing
    function neighbour(step) {
        const i = index + step;
        return index < 0 || i < 0 || i >= ids.length ? -1 : ids[i];
    }

    readonly property var shown: {
        if (index < 0) return [activeId];
        const start = Math.max(0, Math.min(index - 1, ids.length - 3));
        return ids.slice(start, start + 3);
    }

    readonly property bool hovered: hoverCount > 0
    property int hoverCount: 0
    onShownChanged: hoverCount = 0 // delegates are rebuilt; destroyed ones never report leaving

    function goTo(id) {
        if (id > 0) Hyprland.dispatch(`hl.dsp.focus({ workspace = ${id} })`);
    }

    spacing: 8

    Repeater {
        model: root.shown

        NText {
            id: num

            required property int modelData
            readonly property bool active: modelData === root.activeId

            anchors.verticalCenter: parent.verticalCenter
            text: modelData
            color: active ? Theme.accent : numMouse.containsMouse ? Theme.fgBright : Theme.muted
            font.pixelSize: active ? Theme.notchFont : Theme.notchFontSmall

            Behavior on color { ColorAnimation { duration: 150 } }

            MouseArea {
                id: numMouse
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: num.active ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: root.goTo(num.modelData)
                onContainsMouseChanged: root.hoverCount += containsMouse ? 1 : -1
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.goTo(root.neighbour(event.angleDelta.y < 0 ? 1 : -1))
    }
}
