pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
	id: root

	property var model: []
	property int currentIndex: 0
	property string fabIcon: ""
	property bool showLabels: true
	property color containerColor: M3ETheme.colors.surface
	property color activeColor: M3ETheme.colors.onSurface
	property color inactiveColor: M3ETheme.colors.onSurfaceVariant
	property color indicatorColor:
		M3ETheme.colors.secondaryContainer

	signal activated(int index)
	signal fabClicked()

	implicitWidth: 80
	color: root.containerColor
	radius: 0

	Column {
		anchors.top: parent.top
		anchors.topMargin: 12
		anchors.horizontalCenter: parent.horizontalCenter
		spacing: 8

		M3EFab {
			icon: root.fabIcon
			size: "small"
			variant: "surface"
			visible: root.fabIcon !== ""
			anchors.horizontalCenter: parent.horizontalCenter
			onClicked: root.fabClicked()
		}

		Repeater {
			model: root.model

			delegate: M3EButtonBase {
				id: item

				required property var modelData
				required property int index

				width: 80
				height: 72
				Accessible.name: item.modelData.label !== undefined ?
					item.modelData.label : ""
				Accessible.selected: item.index ===
					root.currentIndex

				onClicked: {
					root.currentIndex = item.index;
					root.activated(item.index);
				}

				Rectangle {
					id: indicator
					width: 56
					height: 32
					radius: 16
					anchors.horizontalCenter: parent.horizontalCenter
					y: 8
					color: root.indicatorColor
					scale: item.index === root.currentIndex ?
						1 : 0.7
					opacity: item.index === root.currentIndex ?
						1 : 0
					visible: item.index === root.currentIndex

					Behavior on scale {
						SpringAnimation {
							spring: M3ETheme.motion.springSnappy.spring
							damping:
								M3ETheme.motion.springSnappy.damping
							mass: M3ETheme.motion.springSnappy.mass
							epsilon:
								M3ETheme.motion.springSnappy.epsilon
						}
					}
				}

				M3EIcon {
					anchors.centerIn: indicator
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

				M3EBadge {
					x: indicator.x + indicator.width - 10
					y: indicator.y - 2
					count: item.modelData.badge !== undefined ?
						item.modelData.badge : 0
					dot: item.modelData.badgeDot === true
				}

				M3EText {
					anchors.horizontalCenter: parent.horizontalCenter
					y: 44
					text: item.modelData.label !== undefined ?
						item.modelData.label : ""
					role: "labelMedium"
					color: item.index === root.currentIndex ?
						root.activeColor : root.inactiveColor
					visible: root.showLabels
				}
			}
		}
	}
}
