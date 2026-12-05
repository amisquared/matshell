import QtQuick
import m3e

M3EButtonBase {
	id: root

	property string label: ""
	property string subtitle: ""
	property string icon: ""
	property bool active: false

	implicitHeight: 48
	Accessible.role: Accessible.Button
	Accessible.name: root.label
	Accessible.checkable: true
	Accessible.checked: root.active

	onClicked: {
		root.active = !root.active;
		root.toggled(root.active);
	}

	onPressStarted: {
		ripple.color = root.active ?
			M3ETheme.colors.onSecondaryContainer :
			M3ETheme.colors.onSurface;
		ripple.burst(root.pressX, root.pressY);
	}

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
		anchors.margins: 10
		spacing: 8

		Rectangle {
			width: parent.height /2
			height: parent.height /2
			radius: width / 2
			anchors.verticalCenter: parent.verticalCenter
			color: root.active ?
				M3ETheme.withOpacity(
					M3ETheme.colors.onSecondaryContainer, 0.12) :
				M3ETheme.colors.surfaceContainerHighest

			M3EIcon {
				anchors.centerIn: parent
				name: root.icon
				size: 24
				color: root.active ?
					M3ETheme.colors.onSecondaryContainer :
					M3ETheme.colors.onSurfaceVariant
			}
		}

		Column {
			width: Math.max(0, parent.width - 44)
			anchors.verticalCenter: parent.verticalCenter
			spacing: 2

			M3EText {
				text: root.label
				role: "labelLarge"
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
