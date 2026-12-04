import QtQuick

M3EButtonBase {
	id: root

	property string text: ""
	property string placeholderText: "Search"
	property string leadingIcon: "search"
	property string trailingIcon: ""
	property string trailingText: ""
	property string shape: "full"
	property color containerColor: M3ETheme.colors.surfaceContainerHigh
	property color contentColor: M3ETheme.colors.onSurface
	property color placeholderColor: M3ETheme.colors.onSurfaceVariant

	readonly property real cornerRadius: M3ETheme.radius(root.shape)
	readonly property bool hasTrailing: root.trailingIcon !== "" ||
		root.trailingText !== ""

	implicitWidth: 360
	implicitHeight: 56
	Accessible.role: Accessible.Button
	Accessible.name: root.text !== "" ? root.text :
		root.placeholderText
	Accessible.pressed: root.pressed

	onPressStarted: {
		ripple.color = root.contentColor;
		ripple.burst(root.pressX, root.pressY);
	}

	M3ESurface {
		anchors.fill: parent
		radius: root.cornerRadius
		color: root.containerColor
	}

	M3EStateLayer {
		anchors.fill: parent
		radius: root.cornerRadius
		color: root.contentColor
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
		border.color: root.contentColor
		border.width: 2
		visible: root.focused && !root.pressed && root.enabled
	}

	M3EIcon {
		anchors.left: parent.left
		anchors.leftMargin: 16
		anchors.verticalCenter: parent.verticalCenter
		name: root.leadingIcon
		size: 24
		color: root.placeholderColor
		visible: root.leadingIcon !== ""
	}

	M3EText {
		anchors.left: parent.left
		anchors.leftMargin: root.leadingIcon !== "" ? 52 : 16
		anchors.right: parent.right
		anchors.rightMargin: root.hasTrailing ? 56 : 16
		anchors.verticalCenter: parent.verticalCenter
		text: root.text !== "" ? root.text : root.placeholderText
		role: "bodyLarge"
		color: root.text !== "" ?
			root.contentColor : root.placeholderColor
		elide: Text.ElideRight
	}

	Item {
		anchors.right: parent.right
		anchors.rightMargin: 12
		anchors.verticalCenter: parent.verticalCenter
		width: 32
		height: 32
		visible: root.hasTrailing

		Rectangle {
			anchors.fill: parent
			radius: width / 2
			color: M3ETheme.colors.primaryContainer
			visible: root.trailingText !== ""
		}

		M3EText {
			anchors.centerIn: parent
			text: root.trailingText
			role: "labelLarge"
			color: M3ETheme.colors.onPrimaryContainer
			visible: root.trailingText !== ""
		}

		M3EIcon {
			anchors.centerIn: parent
			name: root.trailingIcon
			size: 24
			color: root.placeholderColor
			visible: root.trailingText === "" &&
				root.trailingIcon !== ""
		}
	}
}
