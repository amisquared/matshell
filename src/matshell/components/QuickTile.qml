import QtQuick
import matshell.m3e

M3EButtonBase {
	id: root

	property string label: ""
	property string subtitle: ""
	property string icon: ""
	property string altIcon: ""
	property string offIcon: ""
	property bool active: false
	property bool togglesOnClick: true

	signal activated()

	implicitHeight: 56
	Accessible.role: Accessible.Button
	Accessible.name: root.label
	Accessible.checkable: true
	Accessible.checked: root.active

	onClicked: {
		if (root.togglesOnClick) {
			root.active = !root.active;
			root.toggled(root.active);
		}
		root.activated();
	}

	onPressStarted: {
		ripple.color = root.active ?
			M3ETheme.colors.onSecondaryContainer :
			M3ETheme.colors.onSurface;
		ripple.burst(root.pressX, root.pressY);
	}

	readonly property string effectiveIcon:
		root.active || root.offIcon === "" ?
			root.icon : root.offIcon

	M3ESurface {
		anchors.fill: parent
		radius: height / 2
		color: root.active ?
			M3ETheme.colors.secondaryContainer :
			M3ETheme.colors.surfaceContainerHigh
	}

	M3EStateLayer {
		anchors.fill: parent
		radius: height / 2
		color: root.active ?
			M3ETheme.colors.onSecondaryContainer :
			M3ETheme.colors.onSurface
		pressed: root.pressed
		hovered: root.hovered
		focused: root.focused && !root.pressed
	}

	M3ERipple {
		id: ripple
		anchors.fill: parent
	}

	Row {
		anchors.fill: parent
		anchors.margins: 8
		spacing: 8

		Rectangle {
			width: 40
			height: 40
			radius: width / 2
			anchors.verticalCenter: parent.verticalCenter
			color: root.active ?
				M3ETheme.withOpacity(
					M3ETheme.colors.onSecondaryContainer, 0.12) :
				M3ETheme.colors.surfaceContainerHighest

			Item {
				anchors.centerIn: parent
				M3EIcon {
					anchors.centerIn: parent
					size: 24
					name: root.effectiveIcon
				}
				M3EIcon {
						anchors.centerIn: parent
						name: root.altIcon ? root.altIcon : ""
						size: 24
						color: M3ETheme.colors.onSurfaceVariant
						opacity: 0.25
				}
			}
		}

		Column {
			width: Math.max(0, parent.width - 48)
			anchors.verticalCenter: parent.verticalCenter
			spacing: -1

			M3EText {
				text: root.label
				role: "labelLarge"
				weightAxis: root.active ? 600 : 500

				Behavior on weightAxis {
					NumberAnimation {
						duration: M3ETheme.motion.short4
						easing.type:
							M3ETheme.motion.standard
					}
				}

				color: root.active ?
					M3ETheme.colors.onSecondaryContainer :
					M3ETheme.colors.onSurface
				width: parent.width
				elide: Text.ElideRight
			}

			M3EText {
				text: root.subtitle
				role: "bodySmall"
				color: root.active ?
					M3ETheme.colors.onSecondaryContainer :
					M3ETheme.colors.onSurfaceVariant
				width: parent.width
				elide: Text.ElideRight
				visible: root.subtitle !== ""
			}
		}
	}
}
