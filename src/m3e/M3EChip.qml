import QtQuick

M3EButtonBase {
	id: root

	property string text: ""
	property string icon: ""
	property string variant: "assist"
	property bool removable: false
	property string trailingIcon: ""
	property string shape: "small"

	signal removed()

	readonly property bool selected: root.checked
	readonly property bool hasTrailing: root.removable ||
		root.trailingIcon !== ""
	readonly property real cornerRadius: M3ETheme.radius(root.shape)
	readonly property color resolvedContainer: {
		if (!root.enabled)
			return root.variant === "input" ?
				M3ETheme.withOpacity(
					M3ETheme.colors.onSurface, 0.12) :
				"transparent";
		if (root.checkable && root.checked)
			return M3ETheme.colors.secondaryContainer;
		switch (root.variant) {
		case "input":
			return M3ETheme.colors.surfaceContainerHigh;
		case "suggestion":
		case "filter":
		case "assist":
		default:
			return "transparent";
		}
	}
	readonly property color resolvedContent: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		if (root.checkable && root.checked)
			return M3ETheme.colors.onSecondaryContainer;
		return M3ETheme.colors.onSurfaceVariant;
	}
	readonly property color resolvedOutline: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		return root.variant === "suggestion" ?
			"transparent" : M3ETheme.colors.outline;
	}

	implicitWidth: chipRow.implicitWidth + 24
	implicitHeight: 32
	checkable: root.variant === "filter"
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

	Row {
		id: chipRow
		anchors.centerIn: parent
		spacing: 8

		M3EIcon {
			name: root.checkable && root.checked ?
				"check" : root.icon
			size: 18
			color: root.resolvedContent
			visible: root.icon !== "" ||
				(root.checkable && root.checked)
			anchors.verticalCenter: parent.verticalCenter
		}

		M3EText {
			text: root.text
			role: "labelLarge"
			color: root.resolvedContent
			anchors.verticalCenter: parent.verticalCenter
		}

		Item {
			width: 20
			height: 20
			visible: root.hasTrailing

			M3EIcon {
				anchors.centerIn: parent
				name: root.trailingIcon !== "" ?
					root.trailingIcon : "close"
				size: 18
				color: root.resolvedContent
			}

			TapHandler {
				enabled: root.enabled
				onTapped: root.removed()
			}
		}
	}
}
