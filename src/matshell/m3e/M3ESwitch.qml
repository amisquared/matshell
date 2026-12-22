import QtQuick

M3EButtonBase {
	id: root

	property string text: ""
	property bool showIcon: true

	checkable: true
	readonly property real trackWidth: 52
	readonly property real trackHeight: 32
	property real thumbPadding: (root.trackHeight - root.currentThumbSize) / 2
	readonly property real currentThumbSize: {
		if (root.pressed)
			return 28;
		return root.checked ? 24 : 16;
	}
	readonly property color trackColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		return root.checked ?
			M3ETheme.colors.primary :
			M3ETheme.colors.surfaceContainerHighest;
	}
	readonly property color thumbColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		return root.checked ?
			M3ETheme.colors.onPrimary :
			M3ETheme.colors.outline;
	}
	readonly property color trackBorder: {
		if (root.checked)
			return "transparent";
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		return M3ETheme.colors.outline;
	}

	implicitWidth: switchRow.implicitWidth
	implicitHeight: 48
	Accessible.role: Accessible.CheckBox
	Accessible.name: root.text
	Accessible.checkable: true
	Accessible.checked: root.checked
	Accessible.pressed: root.pressed

	Row {
		id: switchRow
		anchors.left: parent.left
		anchors.verticalCenter: parent.verticalCenter
		spacing: 12

		Item {
			width: root.trackWidth
			height: root.trackHeight

			Rectangle {
				id: track
				anchors.fill: parent
				radius: height / 2
				color: root.trackColor
				border.color: root.trackBorder
				border.width: root.checked ? 0 : 2

				Behavior on color {
					ColorAnimation {
						duration: M3ETheme.motion.short4
						easing.type: M3ETheme.motion.standard
					}
				}
			}

			M3EStateLayer {
				anchors.fill: parent
				radius: height / 2
				color: root.checked ?
					M3ETheme.colors.primary :
					M3ETheme.colors.onSurface
				pressed: root.pressed
				hovered: root.hovered
				focused: root.focused && !root.pressed
			}

			Rectangle {
				id: thumb
				width: root.currentThumbSize
				height: root.currentThumbSize
				radius: width / 2
				x: root.checked ?
					root.trackWidth - width - root.thumbPadding :
					root.thumbPadding
				anchors.verticalCenter: parent.verticalCenter
				color: root.thumbColor

				Behavior on width {
					NumberAnimation {
						duration: M3ETheme.motion.short3
						easing.type: M3ETheme.motion.standard
					}
				}
				Behavior on height {
					NumberAnimation {
						duration: M3ETheme.motion.short3
						easing.type: M3ETheme.motion.standard
					}
				}
				Behavior on x {
					SpringAnimation {
						spring: M3ETheme.motion.springSnappy.spring
						damping: M3ETheme.motion.springSnappy.damping
						mass: M3ETheme.motion.springSnappy.mass
						epsilon: M3ETheme.motion.springSnappy.epsilon
					}
				}

				M3EIcon {
					anchors.centerIn: parent
					name: "check"
					size: 16
					color: root.trackColor
					visible: root.checked && root.showIcon
					opacity: root.checked ? 1 : 0

					Behavior on opacity {
						NumberAnimation {
							duration: M3ETheme.motion.short3
						}
					}
				}
			}

			Rectangle {
				anchors.fill: parent
				anchors.margins: -3
				radius: height / 2
				color: "transparent"
				border.color: root.enabled ?
					M3ETheme.colors.primary :
					M3ETheme.withOpacity(
						M3ETheme.colors.onSurface, 0.38)
				border.width: 2
				visible: root.focused && root.enabled
			}
		}

		M3EText {
			text: root.text
			role: "bodyLarge"
			color: root.enabled ?
				M3ETheme.colors.onSurface :
				M3ETheme.withOpacity(
					M3ETheme.colors.onSurface, 0.38)
			visible: root.text !== ""
			anchors.verticalCenter: parent.verticalCenter
		}
	}
}
