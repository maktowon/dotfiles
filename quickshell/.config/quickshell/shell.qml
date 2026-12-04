import Quickshell
import QtQuick
import qs.lock
import qs.notch

ShellRoot {
    Variants {
        model: Quickshell.screens

        Wallpaper {}
    }

    Notch {}

    Lock {}
}
