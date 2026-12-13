pragma Singleton
import QtQuick
import Quickshell
import Niri

Niri {
    id: niri

    Component.onCompleted: connect()

    onConnected: console.info("Connected to Niri")
    onErrorOccurred: function(error) {
        console.error("Niri error:", error)
    }
}