import QtQuick
import qs

// Default text style inside the notch
Text {
    color: Theme.fg
    font.family: Theme.fontFamily
    font.pixelSize: Theme.notchFont
    font.bold: true
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
}
