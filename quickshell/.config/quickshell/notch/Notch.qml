import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire
import QtQuick
import qs
import qs.services
import qs.panels
import qs.widgets

// The top-center notch. Collapsed it is a fixed 240x32 pill showing
// [time] [prev · current · next workspace] [date]; hovering a section, Alt+Space or an
// incoming notification grows it into a panel.
//
// Toggle the launcher with: qs ipc call launcher toggle
PanelWindow {
    id: win

    // idle | timer | media | calendar | launcher | banner | osd
    property string mode: "idle"
    property string pendingMode: ""
    property var banner: null

    readonly property var panels: ({
        timer: timerPanel,
        media: mediaPanel,
        calendar: calendarPanel,
        launcher: launcherPanel,
        banner: bannerPanel,
        osd: osdPanel,
    })
    readonly property Item current: panels[mode] ?? null

    readonly property real targetWidth: current
        ? Math.max(Theme.notchWidth, current.width + 2 * Theme.panelPadding)
        : Theme.notchWidth
    readonly property real targetHeight: current
        ? Theme.notchHeight + current.height + Theme.panelPadding
        : Theme.notchHeight

    property real bodyWidth: targetWidth
    property real bodyHeight: targetHeight

    Behavior on bodyWidth { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutQuint } }
    Behavior on bodyHeight { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutQuint } }

    function open(m) {
        if (mode === "launcher") return;
        closeTimer.stop();
        mode = m;
    }

    function close() {
        openTimer.stop();
        closeTimer.stop();
        bannerTimer.stop();
        mode = "idle";
    }

    // Header section under the pointer: timer (time) | media (dots) | calendar (date).
    // "" once the pointer leaves the header row.
    property string hoverZone: ""

    function zoneAt(x) {
        const half = dots.width / 2 + 8;
        const mid = dots.x + dots.width / 2;
        return x < mid - half ? "timer" : x > mid + half ? "calendar" : "media";
    }

    onHoverZoneChanged: {
        if (hoverZone === "" || mode === "launcher" || hoverZone === mode) {
            openTimer.stop();
            return;
        }
        pendingMode = hoverZone;
        openTimer.restart();
    }

    // Transient modes (banner, osd) only take over an idle or transient notch
    readonly property bool canPopUp: mode === "idle" || mode === "banner" || mode === "osd"

    function showBanner(b, timeout) {
        if (!canPopUp) return; // already visible in an open panel
        banner = b;
        mode = "banner";
        bannerTimer.interval = timeout;
        bannerTimer.restart();
    }

    // ── Volume / mic OSD ──
    property string osdKind: "sink"
    // Ignore the burst of changes while nodes bind at startup or the default device switches
    property bool osdArmed: false

    function showOsd(kind) {
        if (!osdArmed || !canPopUp) return;
        osdKind = kind;
        mode = "osd";
        // Track info needs a moment to read; levels are a glance
        bannerTimer.interval = kind === "media" ? 1800 : 750;
        bannerTimer.restart();
    }

    // Volume keys call this too, so the bar shows even when the level is
    // already at 0/100% and nothing changes: qs ipc call osd trigger sink|source|media
    IpcHandler {
        target: "osd"

        function trigger(kind: string): void {
            win.showOsd(kind === "source" || kind === "media" ? kind : "sink");
        }
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    Timer {
        id: osdArm
        interval: 1000
        running: true
        onTriggered: win.osdArmed = true
    }

    Connections {
        target: Pipewire
        function onDefaultAudioSinkChanged() { win.osdArmed = false; osdArm.restart(); }
        function onDefaultAudioSourceChanged() { win.osdArmed = false; osdArm.restart(); }
    }

    Connections {
        target: Pipewire.defaultAudioSink?.audio ?? null
        function onVolumesChanged() { win.showOsd("sink"); }
        function onMutedChanged() { win.showOsd("sink"); }
    }

    Connections {
        target: Pipewire.defaultAudioSource?.audio ?? null
        function onVolumesChanged() { win.showOsd("source"); }
        function onMutedChanged() { win.showOsd("source"); }
    }

    anchors.top: true
    implicitWidth: 760
    implicitHeight: 640
    color: "transparent"

    // Keep windows out from under the collapsed notch
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.notchHeight + Theme.notchMargin

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "qs-notch"
    WlrLayershell.keyboardFocus: mode === "launcher" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Only the notch itself takes input; the rest of the window is click-through
    mask: Region { item: body }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (win.mode === "launcher") win.close();
            else {
                win.close();
                win.mode = "launcher";
            }
        }
    }

    // Click anywhere else closes the launcher
    // (armed a beat after opening: grabbing before the keyboard focus lands clears it at once)
    HyprlandFocusGrab {
        id: grab
        windows: [win]
        onCleared: if (win.mode === "launcher") win.close()
    }

    Timer {
        id: grabDelay
        interval: 150
        onTriggered: grab.active = win.mode === "launcher"
    }

    onModeChanged: {
        grab.active = false;
        if (mode === "launcher") grabDelay.restart();
    }

    Connections {
        target: Notifications

        function onArrived(n) {
            win.showBanner(n, n.urgency === NotificationUrgency.Critical ? 6000 : 3000);
        }
    }

    Connections {
        target: Countdown

        function onFinished(minutes) {
            win.showBanner({ timer: true, minutes }, 8000);
        }
    }

    // Small delay so sweeping the pointer across the top edge doesn't pop panels
    Timer {
        id: openTimer
        interval: 90
        onTriggered: win.open(win.pendingMode)
    }

    Timer {
        id: closeTimer
        interval: 280
        onTriggered: if (win.mode !== "launcher") win.close()
    }

    Timer {
        id: bannerTimer
        onTriggered: if ((win.mode === "banner" || win.mode === "osd") && !hover.hovered) win.close()
    }

    NotchShape {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.notchMargin
        bodyWidth: win.bodyWidth
        bodyHeight: win.bodyHeight
    }

    Item {
        id: body

        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.notchMargin
        width: win.bodyWidth
        height: win.bodyHeight

        HoverHandler {
            id: hover
            onHoveredChanged: {
                if (hovered) closeTimer.stop();
                else {
                    openTimer.stop();
                    if (win.mode !== "idle" && win.mode !== "launcher") closeTimer.restart();
                }
            }
        }

        // ── Header: always the collapsed notch's content ──
        Item {
            id: header
            width: parent.width
            height: Theme.notchHeight

            // Zone tracking. Declared before the dots so their click areas stay
            // on top; hovering a dot reports the media zone through Workspaces.
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
                onEntered: win.hoverZone = win.zoneAt(mouseX)
                onPositionChanged: mouse => win.hoverZone = win.zoneAt(mouse.x)
                onExited: if (!dots.hovered) win.hoverZone = ""
            }

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            NText {
                id: timeText
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(clock.date, "HH:mm")
                font.pixelSize: Theme.notchFont
                color: Theme.nord13
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            Workspaces {
                id: dots
                // centered in the gap between time and date, which differ in width
                x: Math.round((timeText.x + timeText.width + dateText.x - width) / 2)
                anchors.verticalCenter: parent.verticalCenter
                onHoveredChanged: win.hoverZone = hovered ? "media" : ""
            }

            NText {
                id: dateText
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(clock.date, "dd.MM")
                font.pixelSize: Theme.notchFont
                color: Theme.nord15
                Behavior on color { ColorAnimation { duration: 150 } }
            }

        }

        // ── Panel area: clipped so content is revealed as the notch grows ──
        Item {
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            clip: true

            PanelSlot {
                shown: win.mode === "timer"
                TimerPanel { id: timerPanel }
            }

            PanelSlot {
                shown: win.mode === "media"
                MediaPanel { id: mediaPanel }
            }

            PanelSlot {
                shown: win.mode === "calendar"
                CalendarPanel { id: calendarPanel }
            }

            PanelSlot {
                shown: win.mode === "launcher"
                LauncherPanel {
                    id: launcherPanel
                    active: win.mode === "launcher"
                    onDone: win.close()
                }
            }

            PanelSlot {
                shown: win.mode === "banner"
                BannerPanel {
                    id: bannerPanel
                    banner: win.banner
                    width: implicitWidth
                }
            }

            PanelSlot {
                shown: win.mode === "osd"
                OsdPanel {
                    id: osdPanel
                    kind: win.osdKind
                }
            }
        }
    }
}
