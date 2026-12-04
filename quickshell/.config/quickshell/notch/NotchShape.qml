import QtQuick
import qs

// Floating pill: fully round while collapsed, a rounded panel when grown
Rectangle {
    property real bodyWidth: Theme.notchWidth
    property real bodyHeight: Theme.notchHeight

    width: bodyWidth
    height: bodyHeight
    radius: Math.min(bodyHeight / 2, Theme.notchRadius)
    color: Theme.notchBg
}
