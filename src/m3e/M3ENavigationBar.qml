pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
	id: root

	property var model: []
	property int currentIndex: 0
	property bool showLabels: true
	property color containerColor: M3ETheme.colors.surfaceContainer
	property color activeColor: M3ETheme.colors.onSurface
	property color inactiveColor: M3ETheme.colors.onSurfaceVariant
	property color indicatorColor:
		M3ETheme.colors.secondaryContainer

	signal activated(int index)

	implicitHeight: 80
	color: root.containerColor
	radius: 0

	Row {
		anchors.fill: parent

		Repeater {
			model: root.model

			delegate: M3EButtonBase {
				id: item

				required property var modelData
				required property int index

				width: root.width /
					Math.max(1, root.model.length)
				height: root.height
				interactive: root.enabled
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
					width: 64
					height: 32
					radius: 16
					anchors.horizontalCenter: parent.horizontalCenter
					y: 12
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
					x: indicator.x + indicator.width - 12
					y: indicator.y - 2
					count: item.modelData.badge !== undefined ?
						item.modelData.badge : 0
					dot: item.modelData.badgeDot === true
				}

				M3EText {
					anchors.horizontalCenter: parent.horizontalCenter
					y: 48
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
