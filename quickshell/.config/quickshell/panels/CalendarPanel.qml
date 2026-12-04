import Quickshell
import QtQuick
import qs
import qs.services
import qs.widgets

// Month calendar on the left, notification history on the right
Row {
    id: root

    property int monthOffset: 0
    readonly property date today: clock.date
    readonly property date shown: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)

    // 42 cells starting on the Monday before the 1st
    readonly property var cells: {
        const first = new Date(shown.getFullYear(), shown.getMonth(), 1);
        const lead = (first.getDay() + 6) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(first.getFullYear(), first.getMonth(), 1 - lead + i);
            out.push({
                day: d.getDate(),
                inMonth: d.getMonth() === first.getMonth(),
                isToday: d.toDateString() === today.toDateString(),
            });
        }
        return out;
    }

    spacing: 18
    topPadding: Theme.panelTopGap

    // Calendar and notifications get equal halves
    readonly property int columnWidth: 300
    readonly property int cellWidth: Math.floor((columnWidth - 6 * 2) / 7)
    // As tall as the month grid; the notification list scrolls within it
    readonly property real panelHeight: calendar.implicitHeight

    // Always come back to the current month
    onVisibleChanged: if (!visible) monthOffset = 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        id: calendar
        width: root.columnWidth
        spacing: 8

        Item {
            width: parent.width
            height: 28

            IconButton {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.chevronLeft
                baseColor: Theme.nord9
                onClicked: root.monthOffset--
            }

            NText {
                anchors.centerIn: parent
                text: Qt.formatDate(root.shown, "MMMM yyyy")
                color: Theme.nord15

                MouseArea {
                    anchors.fill: parent
                    cursorShape: root.monthOffset !== 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.monthOffset = 0
                }
            }

            IconButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.chevronRight
                baseColor: Theme.nord9
                onClicked: root.monthOffset++
            }
        }

        Grid {
            columns: 7
            columnSpacing: 2
            rowSpacing: 2

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                NText {
                    required property string modelData
                    required property int index
                    width: root.cellWidth
                    height: 24
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: index >= 5 ? Theme.accentAlt : Theme.muted
                    font.pixelSize: Theme.notchFontSmall
                }
            }

            Repeater {
                model: root.cells

                Rectangle {
                    required property var modelData
                    width: root.cellWidth
                    height: 30
                    radius: 15
                    color: modelData.isToday ? Theme.nord15 : "transparent"

                    NText {
                        anchors.centerIn: parent
                        text: parent.modelData.day
                        color: parent.modelData.isToday ? Theme.bg
                            : parent.modelData.inMonth ? Theme.fg : Theme.surfaceHover
                        font.pixelSize: Theme.notchFontSmall
                    }
                }
            }
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => root.monthOffset += event.angleDelta.y > 0 ? -1 : 1
        }
    }

    Rectangle {
        width: 1
        height: root.panelHeight
        color: Theme.surface
    }

    Column {
        width: root.columnWidth
        spacing: 10

        Item {
            width: parent.width
            height: 28

            NText {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
                color: Theme.nord15
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Notifications.list.length > 0
                    text: "Clear"
                    color: clearMouse.containsMouse ? Theme.error : Theme.nord12
                    font.pixelSize: Theme.notchFontSmall

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.clearAll()
                    }
                }

                // Do not disturb
                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Notifications.dnd ? Icons.bellOff : Icons.bell
                    baseColor: Notifications.dnd ? Theme.warning : Theme.nord9
                    font.pixelSize: Theme.notchIcon
                    onClicked: Notifications.dnd = !Notifications.dnd
                }
            }
        }

        ListView {
            width: parent.width
            height: root.panelHeight - 38
            clip: true
            spacing: 8
            model: Notifications.list
            boundsBehavior: Flickable.StopAtBounds

            delegate: NotificationCard {
                required property var modelData
                width: ListView.view.width
                notification: modelData
            }

            add: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: 200; easing.type: Easing.OutCubic }
            }

            NText {
                anchors.centerIn: parent
                visible: Notifications.list.length === 0
                text: Notifications.dnd ? "Do not disturb is on" : "No notifications"
                color: Theme.muted
                font.pixelSize: Theme.notchFontSmall
            }
        }
    }
}
