pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick

// Notification daemon; the notch shows `arrived` as a banner and lists `list`
Singleton {
    id: root

    property bool dnd: false
    // Newest first
    readonly property var list: server.trackedNotifications.values.slice().reverse()

    signal arrived(Notification notification)

    function clearAll() {
        for (const n of server.trackedNotifications.values.slice())
            n.dismiss();
    }

    // Run the default action if the app offered one, then drop it
    function activate(n) {
        const action = n.actions.find(a => a.identifier === "default") ?? null;
        if (action) action.invoke();
        else n.dismiss();
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            // lastGeneration: carried over from before a config reload, already seen
            if (!root.dnd && !n.lastGeneration) root.arrived(n);
        }
    }
}
