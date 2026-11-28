import Quickshell
import QtQuick
import qs

// Full-screen login UI used by the lock screen.
// It only collects input; the owner does the actual authentication.
Item {
    id: root

    property string user: "maktowon"
    property bool userEditable: true
    property bool busy: false
    property string errorText: ""

    signal submitted(string user, string password)

    function focusPassword() {
        passwordField.input.forceActiveFocus();
    }

    function submit() {
        if (busy || passwordField.text === "") return;
        const password = passwordField.text;
        passwordField.text = "";
        root.submitted(userField.text, password);
    }

    Component.onCompleted: focusPassword()

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/wallpaper.png")
        fillMode: Image.PreserveAspectCrop
        smooth: false
    }

    // Dim the wallpaper so the panel stands out
    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        opacity: 0.45
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Column {
        anchors.centerIn: parent
        spacing: 28

        // Date & time
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.fgBright
                font.family: Theme.fontFamily
                font.pixelSize: 96
                font.bold: true
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                color: Theme.accentAlt
                font.family: Theme.fontFamily
                font.pixelSize: 22
                font.bold: true
            }
        }

        // Credentials: username pill, then password pill (Enter submits)
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            LoginField {
                id: userField
                icon: Icons.user
                text: root.user
                input.readOnly: !root.userEditable
                input.activeFocusOnTab: root.userEditable
                onAccepted: root.focusPassword()
            }

            LoginField {
                id: passwordField
                icon: Icons.lock
                masked: true
                input.enabled: !root.busy
                onAccepted: root.submit()
            }

            // Always takes one line of space so the layout doesn't jump
            Text {
                width: userField.width
                text: root.busy ? "Checking…" : (root.errorText || " ")
                color: root.busy ? Theme.muted : Theme.error
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true
            }
        }
    }
}
