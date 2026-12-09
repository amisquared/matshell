import QtQuick

Item {
	id: root

	property string label: ""
	property string placeholderText: ""
	property string supportingText: ""
	property string errorText: ""
	property bool error: false
	property string variant: "filled"
	property string shape: "small"
	property string leadingIcon: ""
	property string trailingIcon: ""
	property bool showClearButton: true
	property color containerColor: "transparent"
	property color contentColor: "transparent"
	property color labelBackground: M3ETheme.colors.surface
	property bool useCustomColors: false
	property alias text: input.text
	property alias echoMode: input.echoMode
	property alias inputMethodHints: input.inputMethodHints
	property alias maximumLength: input.maximumLength
	property alias readOnly: input.readOnly
	property alias validator: input.validator
	readonly property alias textInput: input

	signal accepted()
	signal editingFinished()
	signal textEdited(string text)
	signal trailingClicked()

	readonly property bool outlined: root.variant === "outlined"
	readonly property bool hasText: input.text.length > 0
	readonly property bool floating: input.activeFocus || root.hasText ||
		input.preeditText.length > 0
	readonly property real fieldHeight: 56
	readonly property real cornerRadius: M3ETheme.radius(root.shape)
	readonly property bool hasSupporting:
		root.supportingText !== "" || root.errorText !== ""
	readonly property bool hasLeading: root.leadingIcon !== ""
	readonly property bool hasTrailing: root.trailingIcon !== "" ||
		(root.showClearButton && root.hasText && !root.readOnly)

	readonly property color resolvedContainer: {
		if (root.useCustomColors)
			return root.containerColor;
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.04);
		return root.outlined ?
			"transparent" : M3ETheme.colors.surfaceContainerHighest;
	}
	readonly property color resolvedContent: {
		if (root.useCustomColors)
			return root.contentColor;
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		return M3ETheme.colors.onSurface;
	}
	readonly property color resolvedOutline: {
		if (root.error)
			return M3ETheme.colors.error;
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.12);
		return input.activeFocus ?
			M3ETheme.colors.primary : M3ETheme.colors.outline;
	}
	readonly property color resolvedLabel: {
		if (root.error)
			return M3ETheme.colors.error;
		if (input.activeFocus)
			return M3ETheme.colors.primary;
		if (!root.enabled)
			return M3ETheme.withOpacity(
				M3ETheme.colors.onSurface, 0.38);
		return M3ETheme.colors.onSurfaceVariant;
	}

	implicitWidth: 240
	implicitHeight: root.fieldHeight +
		(root.hasSupporting ? 20 : 0)
	Accessible.role: Accessible.EditableText
	Accessible.name: root.label
	Accessible.description: root.error ?
		(root.errorText !== "" ? root.errorText : root.supportingText) :
		root.supportingText

	onEnabledChanged: {
		if (!root.enabled)
			input.focus = false;
	}

	function forceInputFocus() {
		input.forceActiveFocus();
	}

	Item {
		id: field
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.top: parent.top
		height: root.fieldHeight

		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.LeftButton
			onClicked: input.forceActiveFocus()
		}

		Rectangle {
			id: container
			anchors.fill: parent
			topLeftRadius: root.cornerRadius
			topRightRadius: root.cornerRadius
			bottomLeftRadius: root.outlined ? root.cornerRadius : 0
			bottomRightRadius: root.outlined ? root.cornerRadius : 0
			color: root.resolvedContainer
			border.color: root.outlined ? root.resolvedOutline :
				"transparent"
			border.width: root.outlined ?
				(input.activeFocus || root.error ? 2 : 1) : 0

			Behavior on color {
				ColorAnimation {
					duration: M3ETheme.motion.short4
					easing.type: M3ETheme.motion.standard
				}
			}
		}

		Rectangle {
			anchors.left: parent.left
			anchors.right: parent.right
			anchors.bottom: parent.bottom
			height: input.activeFocus || root.error ? 2 : 1
			color: root.resolvedOutline
			visible: !root.outlined
		}

		M3EIcon {
			anchors.left: parent.left
			anchors.leftMargin: 16
			anchors.verticalCenter: parent.verticalCenter
			name: root.leadingIcon
			size: 24
			color: root.resolvedLabel
			visible: root.hasLeading
		}

		TextInput {
			id: input
			anchors.left: parent.left
			anchors.right: parent.right
			anchors.verticalCenter: parent.verticalCenter
			anchors.verticalCenterOffset: root.floating ? 4 : 0
			anchors.leftMargin: root.hasLeading ? 48 : 16
			anchors.rightMargin: root.hasTrailing ? 48 : 16
			color: root.resolvedContent
			font.family: M3ETheme.fontFamily
			font.pixelSize: 16
			font.weight: 400
			font.variableAxes: Object.assign({},
				M3ETheme.fontVariableAxes, {
					"opsz": 16
				})
			font.letterSpacing: 0.5
			selectionColor: M3ETheme.colors.primary
			selectedTextColor: M3ETheme.colors.onPrimary
			activeFocusOnTab: root.enabled
			enabled: root.enabled
			selectByMouse: true
			clip: true
			verticalAlignment: TextInput.AlignVCenter
			Accessible.name: root.label

			onAccepted: root.accepted()
			onEditingFinished: root.editingFinished()
			onTextEdited: root.textEdited(input.text)
		}

		Item {
			id: labelItem
			x: root.hasLeading ? 48 : 16
			width: Math.min(labelText.implicitWidth,
				field.width - x - 16)
			height: labelText.implicitHeight
			y: root.floating ? (root.outlined ? -8 : 6) :
				(field.height - height) / 2 + 1
			z: 2

			Rectangle {
				anchors.fill: parent
				anchors.margins: -4
				color: root.labelBackground
				visible: root.floating && root.outlined
			}

			M3EText {
				id: labelText
				text: root.label !== "" ? root.label :
					root.placeholderText
				role: "bodyLarge"
				fontSize: root.floating ? 12 : 16
				lineHeightSize: root.floating ? 16 : 24
				color: root.resolvedLabel
				opacity: root.label !== "" ||
					(!root.hasText && !input.activeFocus) ? 1 : 0
				width: parent.width
				elide: Text.ElideRight
			}

			Behavior on y {
				NumberAnimation {
					duration: M3ETheme.motion.short4
					easing.type: M3ETheme.motion.standard
				}
			}
		}

		Item {
			anchors.right: parent.right
			anchors.rightMargin: 4
			anchors.verticalCenter: parent.verticalCenter
			width: root.hasTrailing ? 48 : 0
			height: 48
			visible: root.hasTrailing

			M3EIconButton {
				anchors.centerIn: parent
				size: "small"
				icon: root.trailingIcon !== "" ?
					root.trailingIcon : "close"
				onClicked: {
					if (root.trailingIcon !== "")
						root.trailingClicked();
					else
						input.text = "";
				}
			}
		}
	}

	M3EText {
		anchors.left: parent.left
		anchors.leftMargin: 16
		anchors.top: field.bottom
		anchors.topMargin: 4
		width: parent.width - 32
		text: root.error ?
			(root.errorText !== "" ? root.errorText :
				root.supportingText) : root.supportingText
		role: "bodySmall"
		color: root.error ?
			M3ETheme.colors.error : M3ETheme.colors.onSurfaceVariant
		visible: root.hasSupporting
		elide: Text.ElideRight
	}
}
