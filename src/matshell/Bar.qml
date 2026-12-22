import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import matshell.m3e
import matshell.components
import matshell.services

PanelWindow {
	id: barRoot

	anchors { top: true; left: true; right: true }
	implicitHeight: 40
	exclusiveZone: 40
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Top
	WlrLayershell.namespace: "matshell_status"

	property var wifiManager: null
	property var bluetoothManager: null
	property var pipewireManager: null

	property int unreadCount: 0
	signal quickPanelRequested()
	signal notificationPanelRequested()

	RowLayout {
		anchors.fill: parent
		anchors.leftMargin: 24
		anchors.rightMargin: 24
		spacing: 8

		SystemClock { id: clock }
		M3EButtonBase {
			id: clockButton
			implicitWidth: clockRow.implicitWidth
			implicitHeight: 32
			Accessible.role: Accessible.Button
			Accessible.name: "Notifications"

			onClicked: barRoot.notificationPanelRequested()

			M3ESurface {
				anchors.fill: parent
				radius: height / 2
				color: clockButton.pressed || clockButton.hovered ?
					M3ETheme.colors.surfaceContainerHigh :
					"transparent"
			}

			RowLayout {
				id: clockRow
				anchors.centerIn: parent
				spacing: 6

				Item { implicitWidth: 4 }

				M3EText {
					text: Qt.formatDateTime(clock.date, "HH:mm")
					role: "labelMedium"
					weightAxis: 600
					color: M3ETheme.colors.onSurface
				}
				M3EText {
					text: Qt.formatDateTime(clock.date, "ddd, MMM dd")
					role: "labelMedium"
					weightAxis: 500
					color: M3ETheme.colors.onSurface
				}

				Item { implicitWidth: 4 }

			}

			M3EBadge {
				count: barRoot.unreadCount
				anchors.top: parent.top
				anchors.right: parent.right
				z: 1
			}
		}

		Item { Layout.fillWidth: true }
		
		M3EButtonBase {
			id: statusButton
			implicitWidth: statusRow.implicitWidth
			implicitHeight: 32
			Accessible.name: "System status"

			onClicked: barRoot.quickPanelRequested()

			M3ESurface {
				anchors.fill: parent
				radius: height / 2
				color: statusButton.pressed || statusButton.hovered ?
					M3ETheme.colors.surfaceContainerHigh : "transparent"
			}

			RowLayout {
				id: statusRow
				anchors.centerIn: parent
				spacing: 8

				Item {
					implicitWidth: 32
					implicitHeight: 32
					M3EIcon {
						anchors.centerIn: parent
						size: 12
						name: barRoot.wifiManager &&
							barRoot.wifiManager.currentNetwork ?
							barRoot.wifiManager.getIcon(
								barRoot.wifiManager.currentNetwork) :
							"wifi_off"
						visible: barRoot.wifiManager !== null
					}
					M3EIcon {
						anchors.centerIn: parent
						name: "wifi"
						size: 12
						color: M3ETheme.colors.onSurfaceVariant
						opacity: 0.25
						visible: barRoot.wifiManager !== null
					}
				}
				BatteryIcon {
					Layout.alignment: Qt.AlignVCenter
					visible: UPower.displayDevice !== null
					level: UPower.displayDevice ?
						UPower.displayDevice.percentage : 0
					charging: UPower.displayDevice &&
						(UPower.displayDevice.state === UPowerDeviceState.Charging ||
						UPower.displayDevice.state === UPowerDeviceState.FullyCharged)
				}
				Item { implicitWidth: 2 }
			}
		}
		Item {
			id: mediaIndicator
			
			readonly property bool micActive: DeviceMonitor.micActive
			readonly property bool cameraActive: DeviceMonitor.cameraActive
			readonly property bool active: micActive || cameraActive
			readonly property int iconCount:
				(micActive ? 1 : 0) + (cameraActive ? 1 : 0)
			
			Layout.alignment: Qt.AlignVCenter
			implicitWidth: iconCount === 0 ?
				0 : implicitHeight + (iconCount - 1) * 16
			implicitHeight: 12
			clip: true
			visible: active || implicitWidth > 0.5

			Behavior on opacity {
				NumberAnimation {
					duration: M3ETheme.motion.short4
					easing.type: M3ETheme.motion.standard
				}
			}

			M3ESurface {
				anchors.fill: parent
				radius: height / 2
				color: M3ETheme.colors.success
			}

			Row {
				id: content
				anchors.centerIn: parent

				Item {
					width: mediaIndicator.active ? 6 : 0
					height: 1
					Behavior on width {
						NumberAnimation {
							duration: M3ETheme.motion.medium1
							easing.type: M3ETheme.motion.emphasized
						}
					}
				}

				Item {
					width: mediaIndicator.micActive ? 12 : 0
					height: 12
					clip: true
					Behavior on width {
						NumberAnimation {
							duration: M3ETheme.motion.medium1
							easing.type: M3ETheme.motion.emphasized
						}
					}

					M3EIcon {
						anchors.centerIn: parent
						name: "mic"
						size: 10
						color: M3ETheme.colors.onSuccess
						scale: mediaIndicator.micActive ? 1 : 0.6

						Behavior on opacity {
							NumberAnimation {
								duration: M3ETheme.motion.short4
							}
						}
						Behavior on scale {
							NumberAnimation {
								duration: M3ETheme.motion.short4
								easing.type: M3ETheme.motion.expressive
							}
						}
					}
				}

				Item {
					width: mediaIndicator.micActive && mediaIndicator.cameraActive ? 4 : 0
					height: 1
					Behavior on width {
						NumberAnimation {
							duration: M3ETheme.motion.medium1
							easing.type: M3ETheme.motion.emphasized
						}
					}
				}

				Item {
					width: mediaIndicator.cameraActive ? 12 : 0
					height: 12
					clip: true
					Behavior on width {
						NumberAnimation {
							duration: M3ETheme.motion.medium1
							easing.type: M3ETheme.motion.emphasized
						}
					}

					M3EIcon {
						anchors.centerIn: parent
						name: "videocam"
						size: 8
						color: M3ETheme.colors.onSuccess
						scale: mediaIndicator.cameraActive ? 1 : 0.6

						Behavior on opacity {
							NumberAnimation {
								duration: M3ETheme.motion.short4
							}
						}
						Behavior on scale {
							NumberAnimation {
								duration: M3ETheme.motion.short4
								easing.type: M3ETheme.motion.expressive
							}
						}
					}
				}
				
				Item {
					width: mediaIndicator.active ? 6 : 0
					height: 1
					Behavior on width {
						NumberAnimation {
							duration: M3ETheme.motion.medium1
							easing.type: M3ETheme.motion.emphasized
						}
					}
				}
			}
		}
	}
}