pragma Singleton

import Quickshell
import QtQuick

// Focus timer shown when hovering the clock
Singleton {
    id: root

    property int duration: 30 * 60 // seconds
    property int remaining: duration
    property bool running: false

    // Started at least once and not reset
    readonly property bool active: running || remaining < duration
    readonly property real progress: duration > 0 ? 1 - remaining / duration : 0

    signal finished(int minutes)

    function setMinutes(m) {
        duration = Math.max(1, Math.min(180, m)) * 60;
        remaining = duration;
        running = false;
    }

    function toggle() {
        running = !running;
    }

    function reset() {
        running = false;
        remaining = duration;
    }

    function format(s) {
        const m = Math.floor(s / 60);
        const sec = s % 60;
        return `${m < 10 ? "0" : ""}${m}:${sec < 10 ? "0" : ""}${sec}`;
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            root.remaining -= 1;
            if (root.remaining <= 0) {
                root.running = false;
                root.remaining = root.duration;
                root.finished(root.duration / 60);
            }
        }
    }
}
