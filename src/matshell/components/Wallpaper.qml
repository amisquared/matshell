import QtQuick
import Quickshell
import Quickshell.Wayland

Variants {
    id: root
    model: Quickshell.screens
    property string path
    
    PanelWindow {
        id: wallpaper
        required property var modelData
        screen: modelData    

        anchors { top: true; left: true; bottom: true; right: true; }
        color: "#000000"
        exclusionMode: ExclusionMode.Ignore
        focusable: false
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "matshell_wallpaper"

        Image {
            anchors.fill: parent
            source: root.path !== "" ? "file://" + root.path : ""
			fillMode: Image.PreserveAspectCrop
			asynchronous: true
			cache: false
        }
    }
}