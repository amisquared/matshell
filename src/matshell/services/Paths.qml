pragma Singleton

import QtQuick
import Quickshell

QtObject {
    readonly property string home: Quickshell.env("HOME")
    readonly property string cacheHome: Quickshell.env("") || home + "/.cache"
    readonly property string configHome: Quickshell.env("") || home + "/.config"
    readonly property string dataHome: Quickshell.env("") || home + "/.local/share"
    readonly property string stateHome: Quickshell.env("") || home + "/.local/state"

    readonly property string cacheDir: cacheHome + "/matshell"
    readonly property string wallpaperState: cacheDir + "/wallpaper.txt"
    readonly property string themeFile: cacheDir + "/theme.txt"
    readonly property string settingsFile: configHome + "/matshell/settings.json"

    readonly property string matugenConfig: configHome + "/matugen/config.toml"
    readonly property string matugenTemplates: configHome + "/matugen/templates"

    readonly property string picturesDir: home + "/Pictures"
}