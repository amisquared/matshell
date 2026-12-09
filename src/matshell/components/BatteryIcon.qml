import QtQuick
import matshell.m3e

Item {
	id: root

	// 0..1 charge level, and whether the device is on power.
	property real level: 0
	property bool charging: false

	readonly property bool low: !root.charging && root.level <= 0.2
	readonly property bool full: root.charging && root.level >= 0.995

	// M3E state colors: white normal, red low, green charging.
	readonly property color fillColor:
		root.charging ? M3ETheme.colors.success :
		root.low ? M3ETheme.colors.error :
		M3ETheme.colors.onSurface
	readonly property color textColor:
		root.charging ? M3ETheme.colors.onSuccess :
		root.low ? M3ETheme.colors.onError :
		M3ETheme.colors.surface

	implicitWidth: 29
	implicitHeight: 13

	Accessible.name: "Battery " + Math.round(root.level * 100) +
		"%" + (root.charging ? (root.full ? ", full" : ", charging") : "")

	Rectangle {
		id: body
		width: 26
		height: 13
		radius: 4
		color: root.fillColor

		Behavior on color {
			ColorAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	Rectangle {
		width: 2
		height: 6
		radius: 1
		color: root.fillColor
		anchors.left: body.right
		anchors.leftMargin: 1
		anchors.verticalCenter: body.verticalCenter

		Behavior on color {
			ColorAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	M3EText {
		id: percent
		anchors.centerIn: body
		// Shift right of center while the bolt occupies the left half.
		anchors.horizontalCenterOffset: root.charging ? 2 : 0
		text: Math.round(root.level * 100)
		role: "labelMedium"
		fontSize: 8
		lineHeightSize: 11
		weightAxis: 700
		letterSpacingOverride: -0.2
		color: root.textColor

		Behavior on anchors.horizontalCenterOffset {
			NumberAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}
		Behavior on color {
			ColorAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	M3EIcon {
		id: bolt
		name: "bolt"
		size: 6
		color: root.textColor
		opacity: root.charging ? 1 : 0
		anchors.right: percent.left
		anchors.rightMargin: 1
		anchors.verticalCenter: percent.verticalCenter

		Behavior on opacity {
			NumberAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}
		Behavior on color {
			ColorAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.standard
			}
		}

		// Heartbeat while actively charging; rests when full.
		SequentialAnimation {
			running: root.charging && !root.full
			loops: Animation.Infinite
			NumberAnimation {
				target: bolt
				property: "scale"
				to: 1.25
				duration: 700
				easing.type: Easing.InOutCubic
			}
			NumberAnimation {
				target: bolt
				property: "scale"
				to: 1
				duration: 700
				easing.type: Easing.InOutCubic
			}
		}
	}
}
