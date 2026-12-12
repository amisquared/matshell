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

    function setWallpaper(path) {
        root.path = path;
        root.stateFile.setText(path);
        root.matugen.exec(["matugen", "image", path, "-m", "dark"]);
    }
    Component.onCompleted: {
        const saved = root.stateFile.text().trim();
        if (saved !== "") {
            root.path = saved;
            root.matugen.exec(["matugen", "image", saved, "-m", "dark"]);
        if (root.path !== "")
            root.matugen.exec(["matugen", "image", root.path, "-m", "dark"]);
        }
    }
}