import QtQuick

// Holds one panel below the header; fades and drops in while `shown`
Item {
    id: root

    property bool shown: false
    default property alias content: holder.data

    anchors.fill: parent
    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        NumberAnimation { duration: root.shown ? 260 : 120; easing.type: Easing.OutCubic }
    }

    Item {
        id: holder
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.shown ? 0 : -10
        width: childrenRect.width
        height: childrenRect.height

        Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    }
}
