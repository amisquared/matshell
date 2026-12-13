pragma Singleton

import QtQuick

QtObject {
    id: root

    // Public settings API. SettingsStorage owns the file; the aliases
    // make the values readable and writable from anywhere in the shell.
    // themeMode is "dark" or "light"; it is passed to matugen, which
    // regenerates both the shell palette and the niri colors.
    readonly property SettingsStorage storage: SettingsStorage {}

    property alias dnd: root.storage.dnd
    property alias themeMode: root.storage.themeMode
    property alias notificationTimeout: root.storage.notificationTimeout
}
