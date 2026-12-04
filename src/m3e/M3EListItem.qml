import QtQuick

M3EButtonBase {
	id: root

	property string headline: ""
	property string supportingText: ""
	property string overline: ""
	property string leadingIcon: ""
	property string leadingText: ""
	property string trailingIcon: ""
	property string trailingText: ""
	property bool showDivider: false
	property int leadingSize: 24
	property bool leadingFilled: false

	readonly property bool hasSupporting: root.supportingText !== ""
	readonly property bool hasLeadingText: root.leadingText !== ""
	readonly property real itemHeight:
		root.hasSupporting || root.overline !== "" ? 72 : 56
	readonly property color textColor: root.enabled ?
		M3ETheme.colors.onSurface :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)
	readonly property color secondaryColor: root.enabled ?
		M3ETheme.colors.onSurfaceVariant :
		M3ETheme.withOpacity(M3ETheme.colors.onSurface, 0.38)

	implicitHeight: root.itemHeight
	Accessible.role: Accessible.ListItem
	Accessible.name: root.headline
	Accessible.description: root.supportingText

	onPressStarted: {
		ripple.color = M3ETheme.colors.onSurface;
		ripple.burst(root.pressX, root.pressY);
	}

	M3EStateLayer {
		anchors.fill: parent
		color: M3ETheme.colors.onSurface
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
		radius: M3ETheme.shapes.small
		color: "transparent"
		border.color: M3ETheme.colors.primary
		border.width: 2
		visible: root.focused && root.enabled
	}

	Row {
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.leftMargin: 16
		anchors.rightMargin: 16
		anchors.verticalCenter: parent.verticalCenter
		spacing: 16

		Item {
			width: root.hasLeadingText ? 40 : 24
			height: width
			anchors.verticalCenter: parent.verticalCenter

			Rectangle {
				anchors.fill: parent
				radius: width / 2
				color: M3ETheme.colors.secondaryContainer
				visible: root.hasLeadingText
			}

			M3EText {
				anchors.centerIn: parent
				text: root.leadingText
				role: "titleMedium"
				color: M3ETheme.colors.onSecondaryContainer
				visible: root.hasLeadingText
			}

			M3EIcon {
				anchors.centerIn: parent
				name: root.leadingIcon
				size: root.leadingSize
				filled: root.leadingFilled
				color: root.secondaryColor
				visible: !root.hasLeadingText &&
					root.leadingIcon !== ""
			}
		}

		Column {
			anchors.verticalCenter: parent.verticalCenter
			width: Math.max(0, parent.width -
				(root.hasLeadingText ? 40 : 24) - 16 -
				(root.trailingIcon !== "" ||
					root.trailingText !== "" ? 40 : 0))
			spacing: 2

			M3EText {
				text: root.overline
				role: "labelSmall"
				color: root.secondaryColor
				visible: root.overline !== ""
			}

			M3EText {
				text: root.headline
				role: root.hasSupporting ?
					"bodyLarge" : "bodyLarge"
				color: root.textColor
				width: parent.width
				elide: Text.ElideRight
			}

			M3EText {
				text: root.supportingText
				role: "bodyMedium"
				color: root.secondaryColor
				width: parent.width
				elide: Text.ElideRight
				maximumLineCount: 2
				wrapMode: Text.Wrap
				visible: root.hasSupporting
			}
		}

		Item {
			width: 24
			height: 24
			anchors.verticalCenter: parent.verticalCenter
			visible: root.trailingIcon !== "" ||
				root.trailingText !== ""

			M3EText {
				anchors.centerIn: parent
				text: root.trailingText
				role: "labelLarge"
				color: root.secondaryColor
				visible: root.trailingText !== ""
			}

			M3EIcon {
				anchors.centerIn: parent
				name: root.trailingIcon
				size: 24
				color: root.secondaryColor
				visible: root.trailingText === "" &&
					root.trailingIcon !== ""
			}
		}
	}

	Rectangle {
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.leftMargin: 16
		anchors.rightMargin: 16
		anchors.bottom: parent.bottom
		height: 1
		color: M3ETheme.colors.outlineVariant
		visible: root.showDivider
	}
}
