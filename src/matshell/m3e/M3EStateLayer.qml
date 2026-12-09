import QtQuick

Rectangle {
	id: root

	property bool pressed: false
	property bool hovered: false
	property bool focused: false
	property bool dragged: false

	readonly property real level: {
		if (!root.enabled)
			return 0;
		var value = 0;
		if (root.hovered)
			value = Math.max(value, M3ETheme.state.hover);
		if (root.focused)
			value = Math.max(value, M3ETheme.state.focus);
		if (root.pressed)
			value = Math.max(value, M3ETheme.state.pressed);
		if (root.dragged)
			value = Math.max(value, M3ETheme.state.dragged);
		return value;
	}

	anchors.fill: parent
	radius: 0
	color: M3ETheme.colors.onSurface
	opacity: root.level
	visible: root.level > 0
	antialiasing: true

	Behavior on opacity {
		NumberAnimation {
			duration: M3ETheme.motion.short4
			easing.type: M3ETheme.motion.standard
		}
	}
}
