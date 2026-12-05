import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import m3e

PanelWindow {
	id: barRoot

	anchors { top: true; left: true; right: true }
	implicitHeight: 40
	exclusiveZone: 40
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Top
	WlrLayershell.namespace: "matshell_status"

	property int unreadCount: 0
	signal quickPanelRequested()

	RowLayout {
		anchors.fill: parent
		anchors.leftMargin: 24
		anchors.rightMargin: 24
		spacing: 8

		SystemClock { id: clock }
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

		M3EBadge { count: barRoot.unreadCount }

		Item { Layout.fillWidth: true }

		M3EIconButton {
			size: "small"
			iconSize: 12
			icon: "wifi"
			tooltip: "Wi-Fi"
			onClicked: barRoot.quickPanelRequested()
		}
		M3EIconButton {
			size: "small"
			iconSize: 12
			icon: "battery_full"
			tooltip: "Battery"
		}
	}
}