import Quickshell
import QtQuick
import m3e

ShellRoot {
	Component.onCompleted: {
		M3ETheme.mode = "dark";
	}
	
	Bar { id: bar }
	WifiManager { id: wifiManager }
	BluetoothManager { id: bluetoothManager }
	PipewireManager { id: pipewireManager }
	QuickPanel {
		id: quickPanel
		opened: true
		bluetoothManager: bluetoothManager
		wifiManager: wifiManager
		pipewireManager: pipewireManager
	}

	Connections {
		target: bar
		function onQuickPanelRequested() {
			quickPanel.toggle();
		}
	}
}
