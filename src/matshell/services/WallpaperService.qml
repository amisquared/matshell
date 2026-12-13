import QtQuick
import Quickshell
import Quickshell.Io
import matshell.components

QtObject {
    id: root

    property string path: ""
    property FileView stateFile: FileView {
        path: Paths.wallpaperState
        blockLoading: true
    }

    property Process matugen: Process {}

    function _apply(path) {
        root.path = path;
        root.matugen.exec(["matugen", "image", path, "-m",
            Settings.themeMode === "light" ? "light" : "dark"]);
    }

    function setWallpaper(path) {
        root.stateFile.setText(path);
        root._apply(path);
    }

    // Rerun matugen when the mode changes, so the shell palette and the
    // niri colors both follow it.
    property Connections themeModeConnection: Connections {
        target: Settings

        function onThemeModeChanged() {
            if (root.path !== "")
                root._apply(root.path);
        }
    }

    Component.onCompleted: {
        const saved = root.stateFile.text().trim();
        if (saved !== "")
            root._apply(saved);
    }
}
