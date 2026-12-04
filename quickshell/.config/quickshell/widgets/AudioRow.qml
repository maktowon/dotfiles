import Quickshell.Services.Pipewire
import QtQuick
import qs

// [mute icon] [slider] [percent] for one PipeWire node
Row {
    id: root

    property PwNode node
    property string icon
    property string mutedIcon
    property color color: Theme.accent
    property int iconSize: Theme.notchIcon
    property int textSize: Theme.notchFont
    readonly property real iconWidth: iconSize + 4
    readonly property real textWidth: widest.advanceWidth
    // Slider geometry, so other bars (media progress) can line up with it
    readonly property real sliderX: iconWidth + spacing
    readonly property real sliderWidth: width - iconWidth - textWidth - 2 * spacing

    // Percent column is exactly as wide as "100%", so the gap after the
    // slider matches the gap after the icon
    TextMetrics {
        id: widest
        font.family: Theme.fontFamily
        font.pixelSize: root.textSize
        font.bold: true
        text: "100%"
    }

    // Without a node (an app that isn't playing) the caller sets these and
    // handles edited / muteClicked itself
    property bool muted: node?.audio?.muted ?? true
    property real volume: node?.audio?.volume ?? 0
    property bool offline: false
    property bool dimmed: false

    signal edited(real v)
    signal muteClicked()

    spacing: 12
    opacity: dimmed ? 0.55 : 1

    // Node properties are only live while the node is bound
    PwObjectTracker {
        objects: [root.node]
    }

    IconButton {
        anchors.verticalCenter: parent.verticalCenter
        width: root.iconWidth
        text: root.muted ? root.mutedIcon : root.icon
        baseColor: root.muted ? Theme.muted : root.color
        hoverColor: root.muted ? root.color : Theme.error
        font.pixelSize: root.iconSize
        onClicked: {
            if (root.node) root.node.audio.muted = !root.muted;
            else root.muteClicked();
        }
    }

    Slider {
        anchors.verticalCenter: parent.verticalCenter
        width: root.sliderWidth
        value: root.volume
        fillColor: root.muted ? Theme.muted : root.color
        onMoved: v => {
            if (!root.node) return root.edited(v);
            root.node.audio.muted = false;
            root.node.audio.volume = v;
        }
    }

    NText {
        anchors.verticalCenter: parent.verticalCenter
        width: root.textWidth
        horizontalAlignment: Text.AlignLeft
        text: root.node || root.offline ? `${Math.round(root.volume * 100)}%` : "—"
        color: root.muted ? Theme.muted : Theme.fg
        font.pixelSize: root.textSize
    }
}
