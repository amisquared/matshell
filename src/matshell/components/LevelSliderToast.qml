import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick.Layouts
import matshell.m3e

PanelWindow {
    id: root

    color: "transparent"
    anchors { bottom: true; }
    focusable: false
    WlrLayershell.layer: WlrLayer.Overlay
	exclusiveZone: 0
    implicitWidth: content.implicitWidth + 16
    implicitHeight: content.implicitHeight
    visible: open

    property bool open
    property string level: ""
    property var pipewire
    property var brightness
    readonly property var activeManager:
        level === "brightness" ? brightness : pipewire

    Timer {
		id: hideTimer
		interval: 3000
        onTriggered: {
			if (slider.pressed || slider.dragging)
				hideTimer.restart();
			else
				root.open = false;
		}
	}

    function reveal() {
        open = true;
        hideTimer.restart();
    }

    function setBrightness(v) {
        level = "brightness"
        if (brightness)
            brightness.setPercent(v);
        reveal();
    }

    function setVolume(v) {
        level = "volume"
        if (pipewire)
            pipewire.setVolume(v);
        reveal();
    }

    M3ESurface {
        id: card
        anchors.fill: parent
        radius: M3ETheme.radius("extraLarge")
        color: M3ETheme.colors.surfaceContainerHigh

        implicitWidth: content.implicitWidth
        implicitHeight: content.implicitHeight

        RowLayout {
            id: content
            anchors {
                centerIn: parent
            }

            M3ESplitSlider {
                id: slider
                Layout.fillWidth: true

                trackThickness: 40
                from: 0
                to: 100
                icon: root.level === "brightness" ? "light_mode" :
				    (root.pipewire && root.pipewire.muted ? "volume_off" : "volume_up")
                onValueChanged: {
                    if (!pressed && !dragging)
                        return;
                    if (root.level === "brightness")
                        root.brightness.setPercent(value);
                    else
                        root.pipewire.setVolume(value);
			    }
                onPressedChanged: if (pressed) hideTimer.restart()
			    onDraggingChanged: if (dragging) hideTimer.restart()
            }
        }
    }

    Binding {
		target: slider
		property: "value"
		value: root.level === "brightness" ?
			(root.brightness ? root.brightness.percent : 0) :
			(root.pipewire ? root.pipewire.volume : 0)
		restoreMode: Binding.RestoreBinding
	}

    Timer { 
        interval: 300; 
        repeat: true; 
        running: root.open && root.activeManager && 
            !slider.pressed && !slider.dragging
        onTriggered: root.activeManager.refresh() 
    }

    property var ipc: IpcHandler {
        target: "matshell"

        property real volumeLevel: root.pipewire ? root.pipewire.volume : 0
        	property bool muted: root.pipewire ? root.pipewire.muted : false
		property real brightnessLevel:
			root.brightness ? root.brightness.percent : 0

		function showVolume(): void {
			root.level = "volume";
			root.reveal();
		}

		function showBrightness(): void {
			root.level = "brightness";
			root.reveal();
		}

		function setVolume(value: real): void {
			root.setVolume(value);
		}

		function setBrightness(value: real): void {
			root.setBrightness(value);
		}
    }
}