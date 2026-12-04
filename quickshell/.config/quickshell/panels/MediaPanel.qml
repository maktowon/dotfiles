import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import qs
import qs.services
import qs.widgets

// Now playing, output and input volume, then battery / cpu / ram / temp / network
Column {
    id: root

    // Prefer whatever is playing, else the first player
    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    // Stats row is hidden until the chevron is clicked (kept until the shell restarts)
    property bool showStats: false

    spacing: 14
    topPadding: Theme.panelTopGap
    width: 400

    // Now playing (hidden when no MPRIS player exists):
    //   [prev] [cover — click to play/pause] [next]
    //   progress
    //   artist · album · title
    Column {
        visible: root.player !== null
        width: parent.width
        spacing: 4

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.previous
                baseColor: Theme.nord9
                hoverColor: Theme.nord8
                font.pixelSize: Theme.notchIconLarge
                enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player.previous()
            }

            ClippingRectangle {
                id: cover

                readonly property bool paused: !(root.player?.isPlaying ?? false)

                width: 112
                height: 112
                radius: 12
                color: Theme.surface

                NText {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    text: Icons.music
                    color: Theme.muted
                    font.pixelSize: Theme.notchIcon
                }

                Image {
                    id: art
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }

                // Paused: dim the cover and show a play button
                Rectangle {
                    anchors.fill: parent
                    color: Theme.notchBg
                    opacity: cover.paused ? 0.6 : 0
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                }

                NText {
                    anchors.centerIn: parent
                    text: Icons.play
                    color: Theme.fgBright
                    font.pixelSize: Theme.notchIconLarge
                    opacity: cover.paused ? 1 : 0
                    scale: cover.paused ? 1 : 0.6
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: root.player?.canTogglePlaying ?? false
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player.togglePlaying()
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.next
                baseColor: Theme.nord9
                hoverColor: Theme.nord8
                font.pixelSize: Theme.notchIconLarge
                enabled: root.player?.canGoNext ?? false
                onClicked: root.player.next()
            }
        }

        // Hidden when the player reports no usable timing (e.g. Firefox gives no
        // length and a garbage position), instead of a bar stuck full or empty
        Slider {
            readonly property bool valid: !!root.player
                && root.player.positionSupported && root.player.lengthSupported
                && root.player.length > 1 && root.player.position <= root.player.length

            visible: valid
            // Same length and position as the volume / mic sliders below
            x: sinkRow.sliderX
            width: sinkRow.sliderWidth
            height: 14
            interactive: valid && (root.player?.canSeek ?? false)
            value: valid ? root.player.position / root.player.length : 0
            fillColor: Theme.nord8
            onMoved: v => root.player.position = v * root.player.length
        }

        // Artist on its own line, then album · title (only the parts the player reports)
        Column {
            width: parent.width
            spacing: 0

            NText {
                width: parent.width
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                text: (root.player?.trackArtist ?? "").trim() || root.player?.identity || ""
                color: Theme.nord8
            }

            NText {
                width: parent.width
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                text: [root.player?.trackAlbum, root.player?.trackTitle]
                    .filter(s => s && s.trim() !== "")
                    .join(" · ")
                color: Theme.fg
                font.pixelSize: Theme.notchFontSmall
            }
        }

        // Position is not pushed by MPRIS; poll while visible and playing
        Timer {
            interval: 1000
            repeat: true
            running: root.visible && (root.player?.isPlaying ?? false)
            onTriggered: root.player.positionChanged()
        }
    }

    AudioRow {
        id: sinkRow
        width: parent.width
        node: Pipewire.defaultAudioSink
        icon: Icons.volumeHigh
        mutedIcon: Icons.volumeOff
        color: Theme.volume
    }

    AudioRow {
        width: parent.width
        node: Pipewire.defaultAudioSource
        icon: Icons.mic
        mutedIcon: Icons.micOff
        color: Theme.mic
    }

    // Divider with a gear: click to reveal battery / cpu / ram / temp / network
    Item {
        width: parent.width
        height: 22

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 2
            radius: 1
            color: Theme.surface
        }

        // Gap in the line behind the gear
        Rectangle {
            anchors.centerIn: parent
            width: 36
            height: parent.height
            color: Theme.notchBg
        }

        NText {
            anchors.centerIn: parent
            text: Icons.cog
            color: toggle.containsMouse || root.showStats ? Theme.nord8 : Theme.nord10
            font.pixelSize: Theme.notchIcon
            Behavior on color { ColorAnimation { duration: 120 } }
        }

        MouseArea {
            id: toggle
            anchors.centerIn: parent
            width: 40
            height: parent.height + 8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showStats = !root.showStats
        }
    }

    // Grows open; the notch follows this panel's height
    Item {
        width: parent.width
        height: root.showStats ? stats.implicitHeight : 0
        visible: height > 0
        clip: true

        Behavior on height { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutQuint } }

        SystemRow {
            id: stats
            width: parent.width
            opacity: root.showStats ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }
}
