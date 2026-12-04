import QtQuick
import qs

// Glyph button: tints to hoverColor under the pointer
NText {
    id: root

    property color baseColor: Theme.fg
    property color hoverColor: Theme.accent
    readonly property bool hovered: mouse.containsMouse

    signal clicked

    color: hovered && enabled ? hoverColor : baseColor
    opacity: enabled ? 1 : 0.35
    font.pixelSize: Theme.notchIcon
    horizontalAlignment: Text.AlignHCenter

    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.enabled) root.clicked()
    }
}
