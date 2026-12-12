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
	NotificationService { id: notificationService }
	LevelSliderToast {
		pipewire: pipewireManager
		brightness: brightnessManager
	}
	
	Bar { 
		id: bar 
		bluetoothManager: bluetoothManager
		wifiManager: wifiManager
		pipewireManager: pipewireManager
		unreadCount: notificationService.count
	}
	
	QuickPanel {
		id: quickPanel
		opened: true
		bluetoothManager: bluetoothManager
		brightnessManager: brightnessManager
		wifiManager: wifiManager
		pipewireManager: pipewireManager
		mprisHandler: mprisHandler
		notificationService: notificationService
	}

	MusicCarousel {
		mpris: mprisHandler
	}

	Connections {
		target: bar
		function onQuickPanelRequested() {
			quickPanel.toggle();
		}
		function onNotificationPanelRequested() {
			quickPanel.open();
			quickPanel.openMenu("notifications");
		}
	}
}
