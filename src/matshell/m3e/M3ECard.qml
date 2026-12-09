import QtQuick

M3EButtonBase {
	id: root

	property string variant: "elevated"
	property string shape: "medium"
	property real padding: 16
	property bool clipContent: false
	property color containerColor: "transparent"
	property color contentColor: "transparent"
	property bool useCustomColors: false

	interactive: false
	readonly property real cornerRadius: M3ETheme.radius(root.shape)
	readonly property color resolvedContainer: {
		if (root.useCustomColors)
			return root.containerColor;
		switch (root.variant) {
		case "filled":
			return M3ETheme.colors.surfaceContainerHighest;
		case "outlined":
			return M3ETheme.colors.surface;
		default:
			return M3ETheme.colors.surfaceContainerLow;
		}
	}
	readonly property color resolvedContent:
		root.useCustomColors ? root.contentColor :
		M3ETheme.colors.onSurface
	readonly property color resolvedOutline:
		root.variant === "outlined" ?
		M3ETheme.colors.outlineVariant : "transparent"
	readonly property int cardElevation:
		root.variant === "elevated" && root.enabled ? 1 : 0

	default property alias content: contentItem.data

	Accessible.role: root.interactive ?
		Accessible.Button : Accessible.Grouping

	onPressStarted: {
		ripple.color = M3ETheme.colors.onSurface;
		ripple.burst(root.pressX, root.pressY);
	}

	M3ESurface {
		anchors.fill: parent
		radius: root.cornerRadius
		color: root.resolvedContainer
		elevation: root.cardElevation
		borderColor: root.resolvedOutline
		clipContent: root.clipContent
	}

	M3EStateLayer {
		anchors.fill: parent
		radius: root.cornerRadius
		color: M3ETheme.colors.onSurface
		pressed: root.pressed
		hovered: root.hovered
		focused: root.focused && !root.pressed
	}

	M3ERipple {
		id: ripple
		anchors.fill: parent
		visible: false
	}

	Rectangle {
		anchors.fill: parent
		anchors.margins: -3
		radius: root.cornerRadius + 3
		color: "transparent"
		border.color: M3ETheme.colors.primary
		border.width: 2
		visible: root.interactive && root.focused &&
			!root.pressed && root.enabled
	}

	Item {
		id: contentItem
		anchors.fill: parent
		anchors.margins: root.padding
	}
}
