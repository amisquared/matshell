import QtQuick
import matshell.m3e

M3EButtonBase {
	id: root

	property string icon: ""
	property bool active: false

	implicitHeight: 56
	Accessible.role: Accessible.Button
	Accessible.name: root.icon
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

	M3EIcon {
		anchors.centerIn: parent
		name: root.icon
		size: 24
		color: root.active ?
			M3ETheme.colors.onSecondaryContainer :
			M3ETheme.colors.onSurfaceVariant
	}
}
