import Quickshell
import Quickshell.Io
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
		id: levelToast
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

	property var ipc: IpcHandler {
        target: "matshell"

        property real volumeLevel: pipewireManager ? pipewireManager.volume : 0
        	property bool muted: pipewireManager.pipewire ? pipewireManager.muted : false
		property real brightnessLevel:
			brightnessManager ? brightnessManager.percent : 0

		function showVolume(): void {
			levelToast.level = "volume";
			levelToast.reveal();
		}

		function showBrightness(): void {
			levelToast.level = "brightness";
			levelToast.reveal();
		}

		function setVolume(value: real): void {
			levelToast.setVolume(value);
		}

		function setBrightness(value: real): void {
			levelToast.setBrightness(value);
		}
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
