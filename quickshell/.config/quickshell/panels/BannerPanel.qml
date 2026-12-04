import QtQuick
import qs
import qs.services
import qs.widgets

// Transient popup for a fresh notification or a finished timer
Item {
    id: root

    // A Notification, or { timer: true, minutes } for the focus timer
    property var banner: null

    implicitWidth: 400
    implicitHeight: banner?.timer ? timerRow.implicitHeight : card.implicitHeight

    NotificationCard {
        id: card
        visible: !(root.banner?.timer ?? false)
        width: parent.width
        notification: visible ? root.banner : null
        bodyLines: 2
        color: Theme.notchBg // blend into the notch instead of a card
    }

    Row {
        id: timerRow
        visible: root.banner?.timer ?? false
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        NText {
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.timer
            color: Theme.nord13
            font.pixelSize: Theme.notchIcon
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            NText {
                text: "Time's up"
                color: Theme.fgBright
            }

            NText {
                text: `${root.banner?.minutes ?? 0} minute focus finished`
                color: Theme.muted
                font.pixelSize: Theme.notchFontSmall
            }
        }
    }
}
