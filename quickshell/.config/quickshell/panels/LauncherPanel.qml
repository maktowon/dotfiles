import Quickshell
import Quickshell.Widgets
import QtQuick
import qs
import qs.widgets

// App launcher: type to filter .desktop apps, Enter to launch, Esc to close
Column {
    id: root

    property bool active: false

    signal done

    spacing: 8
    width: 480

    readonly property var apps: {
        const query = search.text.trim().toLowerCase();
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        if (query === "")
            return all.sort((a, b) => a.name.localeCompare(b.name));

        // Name prefix > name substring > generic name / keywords
        const score = e => {
            const name = e.name.toLowerCase();
            if (name.startsWith(query)) return 3;
            if (name.includes(query)) return 2;
            const extra = [e.genericName, ...e.keywords].join(" ").toLowerCase();
            return extra.includes(query) ? 1 : 0;
        };
        return all.map(e => ({ e, s: score(e) }))
            .filter(x => x.s > 0)
            .sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name))
            .map(x => x.e);
    }

    function launch(entry) {
        if (!entry) return;
        entry.execute();
        root.done();
    }

    onActiveChanged: {
        if (!active) return;
        search.text = "";
        list.currentIndex = 0;
        search.forceActiveFocus();
    }

    Rectangle {
        width: parent.width
        height: 40
        radius: height / 2
        color: Theme.surface

        NText {
            id: searchIcon
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.search
            color: Theme.accent
            font.pixelSize: Theme.notchIcon
        }

        TextInput {
            id: search
            anchors.left: searchIcon.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            clip: true
            color: Theme.fgBright
            selectionColor: Theme.accentAlt
            font.family: Theme.fontFamily
            font.pixelSize: Theme.notchFont
            font.bold: true

            onTextChanged: list.currentIndex = 0
            onAccepted: root.launch(root.apps[list.currentIndex])

            Keys.onEscapePressed: root.done()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onBacktabPressed: list.decrementCurrentIndex()

            NText {
                anchors.verticalCenter: parent.verticalCenter
                visible: search.text === ""
                text: "Search apps"
                color: Theme.muted
                font.pixelSize: Theme.notchFont
            }
        }
    }

    ListView {
        id: list
        width: parent.width
        height: Math.max(40, Math.min(contentHeight, 7 * 40))
        clip: true
        model: root.apps
        highlightMoveDuration: 120
        boundsBehavior: Flickable.StopAtBounds

        highlight: Rectangle {
            radius: 10
            color: Theme.surface
        }

        delegate: Item {
            id: row

            required property var modelData
            required property int index

            width: ListView.view.width
            height: 40

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                IconImage {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 24
                    source: Quickshell.iconPath(row.modelData.icon, true)
                }

                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.name
                    color: row.ListView.isCurrentItem ? Theme.nord8 : Theme.fg
                    font.bold: row.ListView.isCurrentItem
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: list.currentIndex = row.index
                onClicked: root.launch(row.modelData)
            }
        }

        NText {
            anchors.centerIn: parent
            visible: root.apps.length === 0
            text: "No matches"
            color: Theme.muted
            font.pixelSize: Theme.notchFontSmall
        }
    }
}
