import QtQuick
import qs

// Horizontal 0..1 slider: click/drag to set, scroll for 5% steps
Item {
    id: root

    property real value: 0
    property color fillColor: Theme.accent
    property bool interactive: true

    signal moved(real value)

    function emit(v) {
        root.moved(Math.max(0, Math.min(1, v)));
    }

    implicitWidth: 240
    implicitHeight: 16

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 4
        radius: height / 2
        color: Theme.surfaceHover

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value))
            height: parent.height
            radius: parent.radius
            color: root.fillColor

            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    Rectangle {
        visible: root.interactive
        x: (root.width - width) * Math.max(0, Math.min(1, root.value))
        anchors.verticalCenter: parent.verticalCenter
        width: mouse.containsMouse || mouse.pressed ? 12 : 8
        height: width
        radius: width / 2
        color: Theme.fgBright

        Behavior on width { NumberAnimation { duration: 120 } }
    }

    MouseArea {
        id: mouse
        enabled: root.interactive
        anchors.fill: parent
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.emit(mouse.x / width)
        onPositionChanged: mouse => { if (pressed) root.emit(mouse.x / width); }
        onWheel: wheel => root.emit(root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
    }
}
