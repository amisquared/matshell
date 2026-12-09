import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import matshell.m3e
import matshell.components
import matshell.menus

PanelWindow {
	id: root

	anchors { top: true; left: true; right: true; bottom: true }
	exclusiveZone: 0
	color: "transparent"
	visible: root.opened || root.closing
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "matshell_quicksettings"
	WlrLayershell.keyboardFocus: root.passThrough ?
		WlrKeyboardFocus.None :
		(root.opened ? WlrKeyboardFocus.OnDemand :
			WlrKeyboardFocus.None)

	property bool opened: false
	property bool closing: false
	property string activeMenu: ""
	property var wifiManager: null
	property var bluetoothManager: null
	property var pipewireManager: null

	readonly property real activeContentHeight: {
		if (root.activeMenu === "wifi")
			return wifiMenu.contentHeight;
		if (root.activeMenu === "bluetooth")
			return bluetoothMenu.contentHeight;
		return contentColumn.implicitHeight + 32;
	}

	Timer {
		id: closeTimer
		interval: M3ETheme.motion.medium2
		onTriggered: root.closing = false
	}

	onOpenedChanged: {
		if (root.opened) {
			root.closing = false;
			closeTimer.stop();
		} else {
			root.activeMenu = "";
			root.closing = true;
			closeTimer.restart();
		}
	}

	function openMenu(name) {
		root.activeMenu = name;
	}

	function closeMenu() {
		root.activeMenu = "";
	}

	Region { id: emptyInputMask }
	Region {
		id: fullInputMask
		item: scrim
	}
	mask: root.passThrough ? emptyInputMask : fullInputMask

	function toggle() {
		if (!root.pinned)
			root.opened = !root.opened;
	}

	function open() {
		if (!root.pinned)
			root.opened = true;
	}

	function close() {
		if (!root.pinned)
			root.opened = false;
	}

	Rectangle {
		id: scrim
		anchors.fill: parent
		color: "transparent"

		TapHandler {
			onTapped: (eventPoint) => {
				var point = shade.mapFromItem(scrim, eventPoint.position);
				if (!shade.contains(point))
					root.close();
			}
		}
	}

	M3ESurface {
		id: shade

		anchors.top: parent.top
		anchors.topMargin: 4
		anchors.right: parent.right
		anchors.rightMargin: 16
		width: Math.min(400, parent.width - 32)
		height: Math.min(root.activeContentHeight, parent.height - 64)
		radius: M3ETheme.shapes.extraLarge
		color: M3ETheme.colors.surfaceContainerLow
		elevation: 3
		clipContent: true

		opacity: root.opened ? 1 : 0
		scale: root.opened ? 1 : 0.96
		transformOrigin: Item.TopRight

		transform: Translate {
			y: root.opened ? 0 : -12

			Behavior on y {
				NumberAnimation {
					duration: M3ETheme.motion.medium2
					easing.type: M3ETheme.motion.emphasized
				}
			}
		}

		Behavior on opacity {
			NumberAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.emphasized
			}
		}

		Behavior on scale {
			NumberAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.emphasized
			}
		}

		Behavior on height {
			NumberAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.emphasized
			}
		}

		Flickable {
			anchors.fill: parent
			anchors.margins: 16
			opacity: root.activeMenu === "" ? 1 : 0
			visible: opacity > 0
			enabled: root.activeMenu === ""
			contentWidth: width
			contentHeight: contentColumn.implicitHeight + 32
			clip: true
			boundsBehavior: Flickable.StopAtBounds

			transform: Translate {
				x: root.activeMenu === "" ? 0 : -24

				Behavior on x {
					NumberAnimation {
						duration: M3ETheme.motion.medium1
						easing.type: M3ETheme.motion.emphasized
					}
				}
			}

			Behavior on opacity {
				NumberAnimation {
					duration: M3ETheme.motion.medium1
					easing.type: M3ETheme.motion.emphasized
				}
			}

			Column {
				id: contentColumn

				width: parent.width
				spacing: 8
				
				RowLayout {
					width: parent.width
					spacing: 8

					Row {
						M3EIconButton {
							icon: "edit"
							size: "small"
							tooltip: "Edit layout"
						}

						M3EIconButton {
							icon: "settings"
							size: "small"
							tooltip: "Settings"
						}
					}

					Item { Layout.fillWidth: true }

					M3EIconButton {
						icon: "power_settings_new"
						size: "small"
						tooltip: "Power"
						Layout.alignment: Qt.AlignVCenter
					}
				}

				M3ESplitSlider {
					width: parent.width
					Layout.fillWidth: true
					icon: "light_mode"
					trackThickness: 40
					from: 0
					to: 100
					value: 60
				}

				M3ESplitSlider {
					width: parent.width
					Layout.fillWidth: true
					icon: "volume_up"
					trackThickness: 40
					from: 0
					to: 100
					stepSize: 1
					value: root.pipewireManager ?
						root.pipewireManager.volume : 0

					onValueChanged: {
						if (!pressed && !dragging)
							return;
						if (root.pipewireManager)
							root.pipewireManager.setVolume(value);
					}
				}

				GridLayout {
					width: parent.width
					columns: 2
					columnSpacing: 8
					rowSpacing: 8

					QuickTile {
						Layout.fillWidth: true
						label: "Wi-Fi"
						subtitle: !active ? "Off" :
							(root.wifiManager &&
							 root.wifiManager.connectedName !== "" ?
								root.wifiManager.connectedName : "On")
						icon: root.wifiManager &&
							root.wifiManager.currentNetwork ?
							root.wifiManager.getIcon(
								root.wifiManager.currentNetwork) :
							"wifi"
						altIcon: "wifi"
						offIcon: "wifi_off"
						active: root.wifiManager ?
							root.wifiManager.enabled : false
						togglesOnClick: false
						onActivated: root.openMenu("wifi")
					}

					QuickTile {
						Layout.fillWidth: true
						label: "Bluetooth"
						subtitle: !active ? "Off" :
							(root.bluetoothManager &&
							 root.bluetoothManager.connectedName !== "" ?
								root.bluetoothManager.connectedName : "On")
						icon: "bluetooth"
						offIcon: "bluetooth_disabled"
						active: root.bluetoothManager ?
							root.bluetoothManager.enabled : false
						togglesOnClick: false
						onActivated: root.openMenu("bluetooth")
					}

					QuickTile {
						Layout.fillWidth: true
						label: "Modes"
						icon: "do_not_disturb_on"
					}

					QuickTile {
						Layout.fillWidth: true
						label: "Airplane mode"
						icon: "airplanemode_inactive"
					}
				}
				GridLayout {
					width: parent.width
					columns: 4
					columnSpacing: 8
					rowSpacing: 8

					QuickButton {
						Layout.fillWidth: true
						Layout.preferredHeight: 52
						icon: "mobile_off"
						active: false
					}
					QuickButton {
						Layout.fillWidth: true
						Layout.preferredHeight: 52
						icon: "sync_disabled"
						active: false
					}
					QuickButton {
						Layout.fillWidth: true
						Layout.preferredHeight: 52
						icon: "videocam_off"
						active: false
					}
					QuickButton {
						Layout.fillWidth: true
						Layout.preferredHeight: 52
						icon: "mic_off"
						active: false
					}
				}

				M3ECard {
					width: parent.width
					height: 88
					padding: 12

					Row {
						anchors.fill: parent
						spacing: 12

						Rectangle {
							width: 56
							height: 56
							radius: 12
							color: M3ETheme.colors.primaryContainer
							anchors.verticalCenter: parent.verticalCenter

							M3EIcon {
								anchors.centerIn: parent
								name: "music_note"
								size: 28
								color: M3ETheme.colors.onPrimaryContainer
							}
						}

						Column {
							width: Math.max(0, parent.width - 140)
							anchors.verticalCenter: parent.verticalCenter
							spacing: 2

							M3EText {
								text: "Now playing"
								role: "titleSmall"
								width: parent.width
								elide: Text.ElideRight
							}

							M3EText {
								text: "No media player"
								role: "bodySmall"
								color: M3ETheme.colors.onSurfaceVariant
								width: parent.width
								elide: Text.ElideRight
							}
						}

						M3EIconButton {
							icon: "play_arrow"
							size: "small"
							anchors.verticalCenter: parent.verticalCenter
						}
					}
				}
			}
		}

		WifiMenu {
			anchors.fill: parent
			opened: root.activeMenu === "wifi"
			manager: root.wifiManager
			onBackRequested: root.closeMenu()
		}

		BluetoothMenu {
			anchors.fill: parent
			opened: root.activeMenu === "bluetooth"
			manager: root.bluetoothManager
			onBackRequested: root.closeMenu()
		}
	}
}
