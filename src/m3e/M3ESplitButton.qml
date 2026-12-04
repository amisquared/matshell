import QtQuick

Item {
	id: root

	property string text: ""
	property string icon: ""
	property string variant: "filled"
	property string menuIcon: "arrow_drop_down"
	property string shape: "full"

	signal clicked()
	signal menuClicked()

	readonly property bool filled:
		root.variant === "filled" || root.variant === "tonal"
	readonly property real cornerRadius: M3ETheme.radius(root.shape)
	readonly property color containerColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		switch (root.variant) {
		case "tonal":
			return M3ETheme.colors.secondaryContainer;
		case "outlined":
			return "transparent";
		case "elevated":
			return M3ETheme.colors.surfaceContainerLow;
		default:
			return M3ETheme.colors.primary;
		}
	}
	readonly property color contentColor: {
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		switch (root.variant) {
		case "tonal":
			return M3ETheme.colors.onSecondaryContainer;
		case "outlined":
		case "elevated":
			return M3ETheme.colors.primary;
		default:
			return M3ETheme.colors.onPrimary;
		}
	}
	readonly property color outlineColor: {
		if (root.variant !== "outlined")
			return "transparent";
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		return M3ETheme.colors.outline;
	}
	readonly property color dividerColor: {
		if (root.variant === "outlined")
			return M3ETheme.colors.outlineVariant;
		return M3ETheme.withOpacity(root.contentColor, 0.20);
	}

	implicitWidth: mainButton.width + menuButton.width
	implicitHeight: 40
	Accessible.role: Accessible.Button
	Accessible.name: root.text
	Accessible.pressed: mainButton.pressed || menuButton.pressed

	M3ESurface {
		anchors.fill: parent
		radius: root.cornerRadius
		color: root.containerColor
		elevation: root.variant === "elevated" && root.enabled ? 1 : 0
		borderColor: root.outlineColor
	}

	M3EButtonBase {
		id: mainButton
		anchors.left: parent.left
		anchors.top: parent.top
		anchors.bottom: parent.bottom
		width: mainRow.implicitWidth + 40
		enabled: root.enabled
		onClicked: root.clicked()

		Rectangle {
			anchors.fill: parent
			topLeftRadius: root.cornerRadius
			bottomLeftRadius: root.cornerRadius
			color: root.contentColor
			opacity: mainButton.pressed ? M3ETheme.state.pressed :
				mainButton.hovered ? M3ETheme.state.hover :
				mainButton.focused ? M3ETheme.state.focus : 0

			Behavior on opacity {
				NumberAnimation {
					duration: M3ETheme.motion.short4
					easing.type: M3ETheme.motion.standard
				}
			}
		}

		Row {
			id: mainRow
			anchors.centerIn: parent
			spacing: 8

			M3EIcon {
				name: root.icon
				size: 20
				color: root.contentColor
				visible: root.icon !== ""
				anchors.verticalCenter: parent.verticalCenter
			}

			M3EText {
				text: root.text
				role: "labelLarge"
				color: root.contentColor
				visible: root.text !== ""
				anchors.verticalCenter: parent.verticalCenter
			}
		}
	}

	Rectangle {
		anchors.left: mainButton.right
		anchors.verticalCenter: parent.verticalCenter
		width: 1
		height: parent.height - 16
		color: root.dividerColor
	}

	M3EButtonBase {
		id: menuButton
		anchors.right: parent.right
		anchors.top: parent.top
		anchors.bottom: parent.bottom
		width: 40
		enabled: root.enabled
		onClicked: root.menuClicked()

		Rectangle {
			anchors.fill: parent
			topRightRadius: root.cornerRadius
			bottomRightRadius: root.cornerRadius
			color: root.contentColor
			opacity: menuButton.pressed ? M3ETheme.state.pressed :
				menuButton.hovered ? M3ETheme.state.hover :
				menuButton.focused ? M3ETheme.state.focus : 0

			Behavior on opacity {
				NumberAnimation {
					duration: M3ETheme.motion.short4
					easing.type: M3ETheme.motion.standard
				}
			}
		}

		M3EIcon {
			anchors.centerIn: parent
			name: root.menuIcon
			size: 20
			color: root.contentColor
		}
	}

	Rectangle {
		anchors.fill: parent
		anchors.margins: -3
		radius: root.cornerRadius + 3
		color: "transparent"
		border.color: root.contentColor
		border.width: 2
		visible: (mainButton.focused || menuButton.focused) &&
			root.enabled
	}
}
