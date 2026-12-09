import QtQuick

M3EButtonBase {
	id: root

	property string text: ""

	checkable: false
	readonly property color activeColor: root.enabled ?
		M3ETheme.colors.primary :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)
	readonly property color inactiveColor: root.enabled ?
		M3ETheme.colors.onSurfaceVariant :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)

	implicitWidth: radioRow.implicitWidth
	implicitHeight: 48
	Accessible.role: Accessible.RadioButton
	Accessible.name: root.text
	Accessible.checkable: true
	Accessible.checked: root.checked
	Accessible.pressed: root.pressed

	onClicked: {
		if (!root.checked) {
			root.checked = true;
			root.toggled(true);
		}
	}

	Row {
		id: radioRow
		anchors.left: parent.left
		anchors.verticalCenter: parent.verticalCenter
		spacing: 12

		Item {
			width: 40
			height: 40
			anchors.verticalCenter: parent.verticalCenter

			Rectangle {
				anchors.centerIn: parent
				width: 20
				height: 20
				radius: 10
				color: "transparent"
				border.color: root.checked ?
					root.activeColor : root.inactiveColor
				border.width: 2

				Behavior on border.color {
					ColorAnimation {
						duration: M3ETheme.motion.short3
						easing.type: M3ETheme.motion.standard
					}
				}
			}

			Rectangle {
				anchors.centerIn: parent
				width: 10
				height: 10
				radius: 5
				color: root.activeColor
				scale: root.checked ? 1 : 0

				Behavior on scale {
					SpringAnimation {
						spring: M3ETheme.motion.springSnappy.spring
						damping: M3ETheme.motion.springSnappy.damping
						mass: M3ETheme.motion.springSnappy.mass
						epsilon: M3ETheme.motion.springSnappy.epsilon
					}
				}
			}

			M3EStateLayer {
				anchors.fill: parent
				radius: width / 2
				color: root.checked ?
					M3ETheme.colors.primary :
					M3ETheme.colors.onSurface
				pressed: root.pressed
				hovered: root.hovered
				focused: root.focused && !root.pressed
			}

			Rectangle {
				anchors.fill: parent
				anchors.margins: -1
				radius: width / 2
				color: "transparent"
				border.color: root.activeColor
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
