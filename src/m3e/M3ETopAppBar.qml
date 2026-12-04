pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
	id: root

	property string title: ""
	property string subtitle: ""
	property string variant: "small"
	property string leadingIcon: "menu"
	property var actions: []
	property color containerColor: M3ETheme.colors.surface
	property color titleColor: M3ETheme.colors.onSurface
	property color actionColor: M3ETheme.colors.onSurfaceVariant

	signal leadingClicked()
	signal actionClicked(int index)

	readonly property bool isSmall:
		root.variant === "small" || root.variant === "center"
	readonly property bool isCenter: root.variant === "center"
	readonly property real barHeight: {
		switch (root.variant) {
		case "medium": return 112;
		case "large": return 152;
		default: return 64;
		}
	}
	readonly property string titleRole: {
		switch (root.variant) {
		case "medium": return "headlineSmall";
		case "large": return "headlineMedium";
		default: return "titleLarge";
		}
	}
	readonly property real titleY: {
		switch (root.variant) {
		case "medium": return 64;
		case "large": return 88;
		default: return 0;
		}
	}
	readonly property bool hasLeading: root.leadingIcon !== ""
	readonly property real actionsWidth:
		root.actions.length * 48 + 8

	implicitHeight: root.barHeight
	color: root.containerColor
	radius: 0

	M3EIconButton {
		visible: root.hasLeading
		icon: root.leadingIcon
		anchors.left: parent.left
		anchors.leftMargin: 4
		y: root.isSmall ?
			(parent.height - height) / 2 : 8
		onClicked: root.leadingClicked()
	}

	Row {
		anchors.right: parent.right
		anchors.rightMargin: 4
		y: root.isSmall ?
			(parent.height - height) / 2 : 8
		spacing: 0

		Repeater {
			model: root.actions

			delegate: M3EIconButton {
				required property var modelData
				required property int index

				icon: modelData
				onClicked: root.actionClicked(index)
			}
		}
	}

	Column {
		anchors.left: parent.left
		anchors.leftMargin: root.isCenter ? 72 :
			(root.isSmall && root.hasLeading ? 64 : 16)
		anchors.right: parent.right
		anchors.rightMargin: root.isCenter ? 72 :
			(root.isSmall ? root.actionsWidth : 16)
		y: root.isSmall ?
			(parent.height - height) / 2 : root.titleY
		spacing: 0

		M3EText {
			text: root.title
			role: root.titleRole
			color: root.titleColor
			width: parent.width
			horizontalAlignment: root.isCenter ?
				Text.AlignHCenter : Text.AlignLeft
			elide: Text.ElideRight
		}

		M3EText {
			text: root.subtitle
			role: "bodyMedium"
			color: M3ETheme.colors.onSurfaceVariant
			width: parent.width
			horizontalAlignment: root.isCenter ?
				Text.AlignHCenter : Text.AlignLeft
			visible: root.subtitle !== ""
			elide: Text.ElideRight
		}
	}
}
