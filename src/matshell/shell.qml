import Quickshell
import Quickshell.Io
import QtQuick
import matshell.m3e
import matshell.services
import matshell.components
import matshell.menus

ShellRoot {
	WifiManager { id: wifiManager }
	BluetoothManager { id: bluetoothManager }
	BrightnessManager { id: brightnessManager }
	PipewireManager { id: pipewireManager }
	MprisHandler { id: mprisHandler }
	NotificationService { id: notificationService }
	WallpaperService { id: wallpaperService }
	Wallpaper { path: wallpaperService.path }
	LevelSliderToast {
		id: levelToast
		pipewire: pipewireManager
		brightness: brightnessManager
	}
	NotificationPopups {
		service: notificationService
	}
	ApplicationMenu {
		id: applicationMenu
	}
	WallpaperMenu {
		id: wallpaperMenu
		service: wallpaperService
	}
	
	Bar { 
		id: bar
		bluetoothManager: bluetoothManager
		wifiManager: wifiManager
		pipewireManager: pipewireManager
		unreadCount: notificationService.count
	}
	
	Taskbar {
		onApplicationMenuRequested: {
			quickPanel.close();
			applicationMenu.toggle();
		}
	}

	QuickPanel {
		id: quickPanel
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

		function setWallpaper(path: string): void {
			wallpaperService.setWallpaper(path);
		}

		function toggleApplicationMenu(): void {
			applicationMenu.toggle();
		}

		function toggleWallpaperMenu(): void {
			wallpaperMenu.toggle();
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

	FileView {
		id: themeFile
		path: Paths.themeFile
		watchChanges: true

		onFileChanged: reload()
		onLoaded: apply()
		onTextChanged: apply()

		function apply() {
			const lines = themeFile.text().trim().split("\n");
			const hex = lines[0].trim();
			if (/^#[0-9a-fA-F]{6}$/.test(hex))
				M3ETheme.seedColor = hex;
			if (lines[1] === "dark" || lines[1] === "light")
				M3ETheme.mode = lines[1].trim();
		}
	}
}
