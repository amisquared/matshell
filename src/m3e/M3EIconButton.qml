import QtQuick

M3EButtonBase {
	id: root

	property string icon: ""
	property string variant: "standard"
	property string size: "medium"
	property string shape: "full"
	property string tooltip: ""
	property bool tooltipVisible: false
	property bool iconFilled: root.checkable && root.checked
	property color containerColor: "transparent"
	property color contentColor: "transparent"
	property bool useCustomColors: false

	readonly property real buttonSize: {
		switch (root.size) {
		case "small": return 32;
		case "large": return 48;
		case "xlarge": return 56;
		default: return 40;
		}
	}
	readonly property real iconSize: {
		switch (root.size) {
		case "small": return 20;
		case "xlarge": return 28;
		default: return 24;
		}
	}
	readonly property real cornerRadius: M3ETheme.radius(root.shape)

	readonly property color resolvedContainer: {
		if (root.useCustomColors)
			return root.containerColor;
		if (!root.enabled)
			return root.variant === "standard" ||
				root.variant === "outlined" ?
				"transparent" :
				M3ETheme.withOpacity(
					M3ETheme.colors.onSurface, 0.12);
		if (root.checkable && root.checked)
			return M3ETheme.colors.primary;
		switch (root.variant) {
		case "filled":
			return M3ETheme.colors.primary;
		case "tonal":
			return M3ETheme.colors.secondaryContainer;
		case "outlined":
		case "standard":
			return "transparent";
		default:
			return "transparent";
		}
	}

	readonly property color resolvedContent: {
		if (root.useCustomColors)
			return root.contentColor;
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		if (root.checkable && root.checked)
			return M3ETheme.colors.onPrimary;
		switch (root.variant) {
		case "filled":
			return M3ETheme.colors.onPrimary;
		case "tonal":
			return M3ETheme.colors.onSecondaryContainer;
		default:
			return M3ETheme.colors.onSurfaceVariant;
		}
	}

	readonly property color resolvedOutline:
		root.variant === "outlined" ?
		(root.enabled ? M3ETheme.colors.outline :
			M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.12)) :
		"transparent"

	implicitWidth: root.buttonSize
	implicitHeight: root.buttonSize
	Accessible.role: Accessible.Button
	Accessible.name: root.tooltip !== "" ? root.tooltip : root.icon
	Accessible.checkable: root.checkable
	Accessible.checked: root.checkable && root.checked
	Accessible.pressed: root.pressed

	onPressStarted: {
		ripple.color = root.resolvedContent;
		ripple.burst(root.pressX, root.pressY);
	}

	M3ESurface {
		anchors.fill: parent
		radius: root.cornerRadius
		color: root.resolvedContainer
		borderColor: root.resolvedOutline
	}

	M3EStateLayer {
		anchors.fill: parent
		radius: root.cornerRadius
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
		anchors.margins: -3
		radius: root.cornerRadius + 3
		color: "transparent"
		border.color: root.resolvedContent
		border.width: 2
		visible: root.focused && !root.pressed && root.enabled
	}

	M3EIcon {
		anchors.centerIn: parent
		name: root.icon
		size: root.iconSize
		color: root.resolvedContent
		filled: root.iconFilled
	}

	Timer {
		id: tooltipTimer
		interval: 500
		running: root.hovered && root.tooltip !== ""
		onTriggered: root.tooltipVisible = true
	}

	onHoveredChanged: {
		if (!root.hovered)
			root.tooltipVisible = false;
	}

	onTooltipChanged: {
		if (root.tooltip === "")
			root.tooltipVisible = false;
	}

	M3ETooltip {
		text: root.tooltip
		shown: root.tooltipVisible
	}
}
