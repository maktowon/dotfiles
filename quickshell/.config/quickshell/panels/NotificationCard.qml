import Quickshell
import Quickshell.Widgets
import QtQuick
import qs
import qs.services
import qs.widgets

// One notification: icon, app, summary, body. Click = default action, x = dismiss
Rectangle {
    id: root

    required property var notification
    property int bodyLines: 3

    implicitHeight: content.implicitHeight + 20
    radius: 12
    color: mouse.containsMouse ? Theme.surfaceHover : Theme.surface

    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Notifications.activate(root.notification)
    }

    Row {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        spacing: 10

        ClippingRectangle {
            id: iconBox
            width: 34
            height: 34
            radius: 8
            color: Theme.bg

            readonly property string source: root.notification?.image
                || (root.notification?.appIcon ? Quickshell.iconPath(root.notification.appIcon, true) : "")

            NText {
                anchors.centerIn: parent
                visible: img.status !== Image.Ready
                text: Icons.bell
                color: root.notification?.urgency === 2 ? Theme.error : Theme.nord15
                font.pixelSize: Theme.notchIcon
            }

            Image {
                id: img
                anchors.fill: parent
                source: iconBox.source
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
        }

        Column {
            width: parent.width - iconBox.width - parent.spacing - 18
            spacing: 2

            NText {
                width: parent.width
                text: root.notification?.appName || "Notification"
                color: Theme.nord9
                font.pixelSize: Theme.notchFontSmall
            }

            NText {
                width: parent.width
                text: root.notification?.summary ?? ""
                color: Theme.fgBright
                font.pixelSize: Theme.notchFont
            }

            NText {
                width: parent.width
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.bodyLines
                color: Theme.fg
                font.pixelSize: Theme.notchFontSmall
                font.bold: false
            }
        }
    }

    IconButton {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 8
        visible: mouse.containsMouse || hovered
        text: Icons.close
        font.pixelSize: Theme.notchIcon
        baseColor: Theme.muted
        hoverColor: Theme.error
        onClicked: root.notification.dismiss()
    }
}
