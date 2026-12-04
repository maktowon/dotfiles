import Quickshell.Networking
import QtQuick
import qs
import qs.services
import qs.widgets

// [battery]  (cpu) (ram) (temp)  [network]
Row {
    id: root

    // Normal → warn → critical
    function level(p, warn, crit, normal) {
        return p >= crit ? Theme.error : p >= warn ? Theme.warning : normal;
    }

    readonly property var device: Networking.devices.values.find(d => d.connected) ?? null
    readonly property bool wifi: device?.type === DeviceType.Wifi
    readonly property real signal: wifi
        ? (device.networks.values.find(n => n.connected)?.signalStrength ?? 0)
        : 0

    readonly property real cell: width / 5

    // Side tile: big icon over a short caption
    component Tile: Column {
        property string icon
        property string caption
        property color color: Theme.fg

        width: root.cell
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        NText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parent.icon
            color: parent.color
            font.pixelSize: Theme.notchIcon
        }

        NText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parent.caption
            color: Theme.muted
            font.pixelSize: Theme.notchFontSmall
        }
    }

    Tile {
        icon: !SysStats.hasBattery ? Icons.plug
            : SysStats.charging ? Icons.batteryCharging : Icons.battery
        caption: SysStats.hasBattery ? `${SysStats.batteryPercent}%` : "AC"
        color: SysStats.hasBattery ? root.level(100 - SysStats.batteryPercent, 80, 90, Theme.success) : Theme.success
    }

    Item {
        width: root.cell
        height: cpu.height

        Gauge {
            id: cpu
            anchors.horizontalCenter: parent.horizontalCenter
            value: SysStats.cpu / 100
            label: `${SysStats.cpu}%`
            icon: Icons.cpu
            color: root.level(SysStats.cpu, 70, 90, Theme.cpu)
        }
    }

    Item {
        width: root.cell
        height: cpu.height

        Gauge {
            anchors.horizontalCenter: parent.horizontalCenter
            value: SysStats.mem / 100
            label: `${SysStats.mem}%`
            icon: Icons.memory
            color: root.level(SysStats.mem, 70, 90, Theme.mem)
        }
    }

    Item {
        width: root.cell
        height: cpu.height

        Gauge {
            anchors.horizontalCenter: parent.horizontalCenter
            value: SysStats.temp / 100
            label: `${SysStats.temp}°`
            icon: Icons.thermometer
            color: root.level(SysStats.temp, 75, 90, Theme.nord13)
        }
    }

    Tile {
        icon: !root.device ? Icons.netOff
            : !root.wifi ? Icons.ethernet
            : root.signal > 0.75 ? Icons.wifi
            : root.signal > 0.5 ? Icons.wifi3
            : root.signal > 0.25 ? Icons.wifi2
            : Icons.wifi1
        caption: !root.device ? "off" : root.wifi ? `${Math.round(root.signal * 100)}%` : "LAN"
        color: root.device ? Theme.net : Theme.error
    }
}
