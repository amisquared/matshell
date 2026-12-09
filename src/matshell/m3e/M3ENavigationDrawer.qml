pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
	id: root

	property var model: []
	property int currentIndex: 0
	property string headline: ""
	property string supportingText: ""
	property string leadingText: ""
	property string leadingIcon: "account_circle"
	property color containerColor:
		M3ETheme.colors.surfaceContainerLow
	property color activeColor: M3ETheme.colors.onSurface
	property color inactiveColor: M3ETheme.colors.onSurfaceVariant
	property color indicatorColor:
		M3ETheme.colors.secondaryContainer

	signal activated(int index)

	implicitWidth: 360
	color: root.containerColor
	radius: 0

	Column {
		anchors.top: parent.top
		anchors.topMargin: 16
		anchors.left: parent.left
		anchors.right: parent.right
		spacing: 8

		Row {
			anchors.left: parent.left
			anchors.leftMargin: 16
			anchors.right: parent.right
			anchors.rightMargin: 16
			spacing: 16
			height: 72

			Item {
				width: 40
				height: 40
				anchors.verticalCenter: parent.verticalCenter

				Rectangle {
					anchors.fill: parent
					radius: width / 2
					color: M3ETheme.colors.primaryContainer
					visible: root.leadingText !== ""
				}

				M3EText {
					anchors.centerIn: parent
					text: root.leadingText
					role: "titleMedium"
					color: M3ETheme.colors.onPrimaryContainer
					visible: root.leadingText !== ""
				}

				M3EIcon {
					anchors.centerIn: parent
					name: root.leadingIcon
					size: 32
					color: root.inactiveColor
					visible: root.leadingText === "" &&
						root.leadingIcon !== ""
				}
			}

			Column {
				anchors.verticalCenter: parent.verticalCenter
				width: Math.max(0, parent.width - 72)
				spacing: 2

				M3EText {
					text: root.headline
					role: "titleMedium"
					color: root.activeColor
					elide: Text.ElideRight
					width: parent.width
				}

				M3EText {
					text: root.supportingText
					role: "bodyMedium"
					color: root.inactiveColor
					elide: Text.ElideRight
					width: parent.width
					visible: root.supportingText !== ""
				}
			}
		}

		M3EDivider {
			width: parent.width - 32
			anchors.horizontalCenter: parent.horizontalCenter
		}

		Repeater {
			model: root.model

			delegate: M3EButtonBase {
				id: item

				required property var modelData
				required property int index

				width: root.width - 24
				height: 56
				x: 12
				Accessible.name: item.modelData.label !== undefined ?
					item.modelData.label : ""
				Accessible.selected: item.index ===
					root.currentIndex

				onClicked: {
					root.currentIndex = item.index;
					root.activated(item.index);
				}

				M3ESurface {
					anchors.fill: parent
					radius: height / 2
					color: item.index === root.currentIndex ?
						root.indicatorColor : "transparent"
				}

				M3EStateLayer {
					anchors.fill: parent
					radius: height / 2
					color: item.index === root.currentIndex ?
						M3ETheme.colors.onSecondaryContainer :
						root.inactiveColor
					pressed: item.pressed
					hovered: item.hovered
					focused: item.focused && !item.pressed
				}

				M3EIcon {
					id: drawerIcon
					anchors.left: parent.left
					anchors.leftMargin: 16
					anchors.verticalCenter: parent.verticalCenter
					name: item.index === root.currentIndex &&
						item.modelData.activeIcon !== undefined ?
						item.modelData.activeIcon :
						item.modelData.icon
					size: 24
					filled: item.index === root.currentIndex
					color: item.index === root.currentIndex ?
						M3ETheme.colors.onSecondaryContainer :
						root.inactiveColor
				}

				M3EText {
					anchors.left: drawerIcon.right
					anchors.leftMargin: 12
					anchors.right: parent.right
					anchors.rightMargin: 16
					anchors.verticalCenter: parent.verticalCenter
					text: item.modelData.label !== undefined ?
						item.modelData.label : ""
					role: "labelLarge"
					color: item.index === root.currentIndex ?
						root.activeColor : root.inactiveColor
					elide: Text.ElideRight
				}

				M3EBadge {
					anchors.right: parent.right
					anchors.rightMargin: 16
					anchors.verticalCenter: parent.verticalCenter
					count: item.modelData.badge !== undefined ?
						item.modelData.badge : 0
					dot: item.modelData.badgeDot === true
				}
			}
		}
	}
}
