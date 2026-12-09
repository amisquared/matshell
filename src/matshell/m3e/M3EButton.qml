import QtQuick

M3EButtonBase {
	id: root

	property string text: ""
	property string icon: ""
	property string variant: "filled"
	property string size: "medium"
	property string shape: "full"
	property bool loading: false
	property color containerColor: "transparent"
	property color contentColor: "transparent"
	property color outlineColor: "transparent"
	property bool useCustomColors: false

	readonly property real buttonHeight: {
		switch (root.size) {
		case "small": return 32;
		case "large": return 48;
		case "xlarge": return 56;
		default: return 40;
		}
	}
	readonly property real horizontalPadding: {
		switch (root.size) {
		case "small": return 16;
		case "xlarge": return 32;
		default: return 24;
		}
	}
	readonly property real iconSize: {
		switch (root.size) {
		case "small": return 18;
		case "large": return 24;
		case "xlarge": return 24;
		default: return 20;
		}
	}
	readonly property string labelRole:
		root.size === "small" ? "labelMedium" : "labelLarge"
	readonly property real cornerRadius: M3ETheme.radius(root.shape)
	readonly property bool isFilled:
		root.variant === "filled" || root.variant === "tonal"
	readonly property bool isOutlined: root.variant === "outlined"

	readonly property color resolvedContainer: {
		if (root.useCustomColors)
			return root.containerColor;
		if (!root.enabled)
			return root.isFilled || root.variant === "elevated" ?
				M3ETheme.withOpacity(
					M3ETheme.colors.onSurface, 0.12) :
				"transparent";
		if (root.checkable && root.checked)
			return M3ETheme.colors.primary;
		switch (root.variant) {
		case "tonal":
			return M3ETheme.colors.secondaryContainer;
		case "elevated":
			return M3ETheme.colors.surfaceContainerLow;
		case "outlined":
		case "text":
			return "transparent";
		default:
			return M3ETheme.colors.primary;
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
		case "tonal":
			return M3ETheme.colors.onSecondaryContainer;
		case "elevated":
		case "outlined":
		case "text":
			return M3ETheme.colors.primary;
		default:
			return M3ETheme.colors.onPrimary;
		}
	}

	readonly property color resolvedOutline: {
		if (root.useCustomColors)
			return root.outlineColor;
		if (!root.isOutlined)
			return "transparent";
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		return M3ETheme.colors.outline;
	}

	readonly property int buttonElevation:
		root.variant === "elevated" && root.enabled ? 1 : 0

	implicitWidth: Math.max(
		root.buttonHeight,
		contentRow.implicitWidth + root.horizontalPadding * 2)
	implicitHeight: root.buttonHeight
	Accessible.role: Accessible.Button
	Accessible.name: root.text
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
		elevation: root.buttonElevation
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
		visible: root.focused && !root.pressed &&
			root.enabled && !root.loading
	}

	Row {
		id: contentRow
		anchors.centerIn: parent
		spacing: 8

		Item {
			width: root.iconSize
			height: root.iconSize
			visible: root.loading || root.icon !== ""
			anchors.verticalCenter: parent.verticalCenter

			M3EIcon {
				id: spinner
				anchors.fill: parent
				name: "progress_activity"
				size: root.iconSize
				color: root.resolvedContent
				visible: root.loading

				RotationAnimator on rotation {
					from: 0
					to: 360
					duration: 900
					loops: Animation.Infinite
					running: root.loading
				}
			}

			M3EIcon {
				anchors.fill: parent
				name: root.icon
				size: root.iconSize
				color: root.resolvedContent
				visible: !root.loading && root.icon !== ""
			}
		}

		M3EText {
			text: root.text
			role: root.labelRole
			color: root.resolvedContent
			visible: root.text !== ""
			anchors.verticalCenter: parent.verticalCenter
		}
	}
}
