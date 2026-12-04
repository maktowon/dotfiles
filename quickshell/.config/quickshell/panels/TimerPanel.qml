import QtQuick
import qs
import qs.services
import qs.widgets

// Focus timer: presets, scroll the digits to adjust minutes, play/pause/reset
Column {
    id: root

    spacing: 14
    width: 300

    NText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Countdown.format(Countdown.remaining)
        color: Theme.nord13
        font.pixelSize: 44

        WheelHandler {
            enabled: !Countdown.running
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => Countdown.setMinutes(Countdown.duration / 60 + (event.angleDelta.y > 0 ? 1 : -1))
        }
    }

    // Presets
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        Repeater {
            model: [5, 15, 30, 60]

            Rectangle {
                id: chip

                required property int modelData
                readonly property bool selected: Countdown.duration === modelData * 60

                width: 52
                height: 26
                radius: height / 2
                color: selected ? Theme.nord13 : chipMouse.containsMouse ? Theme.surfaceHover : Theme.surface

                Behavior on color { ColorAnimation { duration: 120 } }

                NText {
                    anchors.centerIn: parent
                    text: `${chip.modelData}m`
                    color: chip.selected ? Theme.bg : Theme.fg
                    font.pixelSize: Theme.notchFontSmall
                }

                MouseArea {
                    id: chipMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Countdown.setMinutes(chip.modelData)
                }
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 28

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.replay
            baseColor: Theme.nord12
            enabled: Countdown.active
            onClicked: Countdown.reset()
        }

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            text: Countdown.running ? Icons.pause : Icons.play
            baseColor: Theme.nord14
            hoverColor: Theme.fgBright
            font.pixelSize: Theme.notchIcon
            onClicked: Countdown.toggle()
        }

        // Keeps the play button centered
        Item {
            width: 20
            height: 1
        }
    }
}
