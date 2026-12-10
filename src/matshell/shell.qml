import Quickshell
import QtQuick
import matshell.m3e
import matshell.services
import matshell.components

ShellRoot {
	Component.onCompleted: {
		M3ETheme.mode = "dark";
	}

	WifiManager { id: wifiManager }
	BluetoothManager { id: bluetoothManager }
	BrightnessManager { id: brightnessManager }
	PipewireManager { id: pipewireManager }
	MprisHandler { id: mprisHandler }
	
	Bar { 
		id: bar 
		bluetoothManager: bluetoothManager
		wifiManager: wifiManager
		pipewireManager: pipewireManager
	}
	
	QuickPanel {
		id: quickPanel
		opened: true
		bluetoothManager: bluetoothManager
		brightnessManager: brightnessManager
		wifiManager: wifiManager
		pipewireManager: pipewireManager
		mprisHandler: mprisHandler
	}

	MusicCarousel {
		mpris: mprisHandler
	}

	Connections {
		target: bar
		function onQuickPanelRequested() {
			quickPanel.toggle();
		}
	}
}
