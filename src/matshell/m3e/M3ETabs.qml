pragma ComponentBehavior: Bound
import QtQuick

Item {
	id: root

	property var model: []
	property int currentIndex: 0
	property string variant: "primary"
	property color activeColor: M3ETheme.colors.primary
	property color inactiveColor: M3ETheme.colors.onSurfaceVariant

	signal activated(int index)

	readonly property int count: root.model.length
	readonly property bool primary: root.variant === "primary"
	readonly property real tabWidth:
		root.count > 0 ? root.width / root.count : root.width

	implicitHeight: 48

	Row {
		anchors.fill: parent

		Repeater {
			model: root.model

			delegate: M3EButtonBase {
				id: tab

				required property var modelData
				required property int index

				width: root.tabWidth
				height: root.height
				Accessible.role: Accessible.PageTab
				Accessible.name: tab.label
				Accessible.selected: tab.index ===
					root.currentIndex

				readonly property string label:
					typeof tab.modelData === "string" ?
					tab.modelData :
					(tab.modelData.label !== undefined ?
						tab.modelData.label : "")
				readonly property string icon:
					typeof tab.modelData === "object" &&
					tab.modelData.icon !== undefined ?
					tab.modelData.icon : ""

				onClicked: {
					root.currentIndex = tab.index;
					root.activated(tab.index);
				}

				M3EStateLayer {
					anchors.fill: parent
					color: root.activeColor
					pressed: tab.pressed
					hovered: tab.hovered
					focused: tab.focused && !tab.pressed
				}

				Rectangle {
					anchors.horizontalCenter: parent.horizontalCenter
					anchors.bottom: parent.bottom
					width: root.primary ?
						Math.max(16, parent.width - 16) :
						parent.width
					height: root.primary ? 3 : 2
					radius: root.primary ? 3 : 0
					color: root.activeColor
					opacity: tab.index === root.currentIndex ? 1 : 0
					scale: tab.index === root.currentIndex ? 1 : 0.6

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

				Row {
					anchors.centerIn: parent
					spacing: 8

					M3EIcon {
						name: tab.icon
						size: 22
						color: tab.index === root.currentIndex ?
							root.activeColor : root.inactiveColor
						visible: tab.icon !== ""
						anchors.verticalCenter: parent.verticalCenter
					}

					M3EText {
						text: tab.label
						role: "titleSmall"
						color: tab.index === root.currentIndex ?
							root.activeColor : root.inactiveColor
						anchors.verticalCenter: parent.verticalCenter
					}
				}
			}
		}
	}
}
