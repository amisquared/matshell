import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // Persists the settings to ~/.config/matshell/settings.json. A missing
    // file means defaults; it is created on the first change and reloaded
    // when edited by hand. Reloading after a save also attaches the change
    // watcher if the directory did not exist yet.
    readonly property FileView file: FileView {
        path: Paths.settingsFile
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onSaved: reload()

        JsonAdapter {
            id: adapter

            property bool dnd: false
            property string themeMode: "dark"
            property int notificationTimeout: 5000
        }
    }

    property alias dnd: adapter.dnd
    property alias themeMode: adapter.themeMode
    property alias notificationTimeout: adapter.notificationTimeout
}
