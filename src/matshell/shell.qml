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
	QuickPanel {
		id: quickPanel
		opened: true
		bluetoothManager: bluetoothManager
		wifiManager: wifiManager
	}

	Connections {
		target: bar
		function onQuickPanelRequested() {
			quickPanel.toggle();
		}
	}
}
