import QtQuick

M3EButtonBase {
	id: root

	property string icon: ""
	property string text: ""
	property string variant: "primary"
	property string size: "regular"
	property string shape: ""
	property bool lowered: false

	readonly property bool extended: root.text !== ""
	readonly property real fabHeight: {
		if (root.extended)
			return 56;
		switch (root.size) {
		case "small": return 40;
		case "large": return 96;
		default: return 56;
		}
	}
	readonly property real iconSize: {
		if (root.extended)
			return 24;
		switch (root.size) {
		case "small": return 24;
		case "large": return 36;
		default: return 24;
		}
	}
	readonly property real horizontalPadding:
		root.extended ? 20 : 0
	readonly property real computedRadius: {
		if (root.shape !== "")
			return M3ETheme.radius(root.shape);
		if (root.size === "large" && !root.extended)
			return M3ETheme.shapes.extraLarge;
		if (root.size === "small")
			return M3ETheme.shapes.medium;
		return M3ETheme.shapes.large;
	}

	readonly property color resolvedContainer: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		switch (root.variant) {
		case "secondary":
			return M3ETheme.colors.secondaryContainer;
		case "tertiary":
			return M3ETheme.colors.tertiaryContainer;
		case "surface":
			return M3ETheme.colors.surfaceContainerHigh;
		default:
			return M3ETheme.colors.primaryContainer;
		}
	}

	readonly property color resolvedContent: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		switch (root.variant) {
		case "secondary":
			return M3ETheme.colors.onSecondaryContainer;
		case "tertiary":
			return M3ETheme.colors.onTertiaryContainer;
		case "surface":
			return M3ETheme.colors.primary;
		default:
			return M3ETheme.colors.onPrimaryContainer;
		}
	}

	implicitWidth: root.extended ?
		root.horizontalPadding * 2 + fabContent.implicitWidth :
		root.fabHeight
	implicitHeight: root.fabHeight
	scale: 1.0
	Accessible.role: Accessible.Button
	Accessible.name: root.text !== "" ? root.text : root.icon
	Accessible.pressed: root.pressed

	Behavior on scale {
		SpringAnimation {
			spring: M3ETheme.motion.springSnappy.spring
			damping: M3ETheme.motion.springSnappy.damping
			mass: M3ETheme.motion.springSnappy.mass
			epsilon: M3ETheme.motion.springSnappy.epsilon
		}
	}

	onPressedChanged: root.scale = root.pressed ? 0.94 : 1.0

	onPressStarted: {
		ripple.color = root.resolvedContent;
		ripple.burst(root.pressX, root.pressY);
	}

	M3ESurface {
		anchors.fill: parent
		radius: root.computedRadius
		color: root.resolvedContainer
		elevation: root.lowered ? 1 : 3
	}

	M3EStateLayer {
		anchors.fill: parent
		radius: root.computedRadius
		color: root.resolvedContent
		pressed: root.pressed
		hovered: root.hovered
		focused: root.focused && !root.pressed
	}

	M3ERipple {
		id: ripple
		anchors.fill: parent
	}

	Rectangle {
		anchors.fill: parent
		anchors.margins: -4
		radius: root.computedRadius + 4
		color: "transparent"
		border.color: root.resolvedContent
		border.width: 2
		visible: root.focused && !root.pressed && root.enabled
	}

	Row {
		id: fabContent
		anchors.centerIn: parent
		spacing: 12

		M3EIcon {
			anchors.verticalCenter: parent.verticalCenter
			name: root.icon
			size: root.iconSize
			color: root.resolvedContent
		}

		M3EText {
			text: root.text
			role: "labelLarge"
			color: root.resolvedContent
			visible: root.text !== ""
			anchors.verticalCenter: parent.verticalCenter
		}
	}
}
