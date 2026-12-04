import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import qs
import qs.widgets

// Brief popup after a key press: volume / mic level, or now playing after a
// media key (play/pause, next, previous)
Item {
    id: root

    // "sink" (output), "source" (microphone) or "media"
    property string kind: "sink"
    readonly property bool mic: kind === "source"
    readonly property bool media: kind === "media"

    // Same pick as the media panel: whatever is playing, else the first player
    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    width: media ? 320 : 240
    implicitHeight: (media ? track.implicitHeight : row.implicitHeight) + 4

    AudioRow {
        id: row
        visible: !root.media
        width: parent.width
        node: root.mic ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink
        icon: root.mic ? Icons.mic : Icons.volumeHigh
        mutedIcon: root.mic ? Icons.micOff : Icons.volumeOff
        color: root.mic ? Theme.mic : Theme.volume
    }

    // [cover] artist / album · title [play state]
    Row {
        id: track
        visible: root.media
        width: parent.width
        spacing: 12

        ClippingRectangle {
            id: cover
            anchors.verticalCenter: parent.verticalCenter
            width: 48
            height: 48
            radius: 8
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
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - cover.width - playState.width - 2 * parent.spacing

            NText {
                width: parent.width
                text: (root.player?.trackArtist ?? "").trim() || root.player?.identity || "Nothing playing"
                color: Theme.nord8
            }

            NText {
                width: parent.width
                visible: text !== ""
                text: [root.player?.trackAlbum, root.player?.trackTitle]
                    .filter(s => s && s.trim() !== "")
                    .join(" · ")
                color: Theme.fg
                font.pixelSize: Theme.notchFontSmall
            }
        }

        NText {
            id: playState
            anchors.verticalCenter: parent.verticalCenter
            text: root.player?.isPlaying ? Icons.play : Icons.pause
            color: root.player?.isPlaying ? Theme.nord14 : Theme.nord12
            font.pixelSize: Theme.notchIcon
        }
    }
}
