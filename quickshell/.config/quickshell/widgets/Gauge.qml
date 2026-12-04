import QtQuick
import QtQuick.Shapes
import qs

// 270° ring gauge open at the bottom: value in the middle, icon in the gap
Item {
    id: root

    property real value: 0 // 0..1
    property string label
    property string icon
    property color color: Theme.accent

    readonly property real size: 56
    readonly property real stroke: 5
    readonly property real r: (size - stroke) / 2

    implicitWidth: size
    implicitHeight: size

    Behavior on value { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Track
        ShapePath {
            strokeColor: Theme.surface
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: root.r
                radiusY: root.r
                startAngle: 135
                sweepAngle: 270
            }
        }

        // Value
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: root.r
                radiusY: root.r
                startAngle: 135
                sweepAngle: 270 * Math.max(0.001, Math.min(1, root.value))
            }
        }
    }

    NText {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -2
        text: root.label
        color: Theme.fgBright
        font.pixelSize: Theme.notchFontSmall
    }

    NText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -3
        text: root.icon
        color: root.color
        font.pixelSize: Theme.notchIcon
    }
}
