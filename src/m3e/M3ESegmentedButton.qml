pragma ComponentBehavior: Bound
import QtQuick

Item {
	id: root

	property var model: []
	property int selectedIndex: 0
	property bool selectionRequired: true
	property bool showCheckmark: true
	property string shape: "full"
	property alias currentIndex: root.selectedIndex

	signal selected(int index)

	readonly property int count: root.model.length
	readonly property real segmentWidth:
		root.count > 0 ? root.width / root.count : 0
	readonly property real cornerRadius: M3ETheme.radius(root.shape)

	implicitWidth: root.count * 96
	implicitHeight: 40

	M3ESurface {
		anchors.fill: parent
		radius: root.cornerRadius
		color: "transparent"
		borderColor: M3ETheme.colors.outline
	}

	Row {
		anchors.fill: parent

		Repeater {
			model: root.model

			delegate: M3EButtonBase {
				id: segment

				required property var modelData
				required property int index

				readonly property bool selected:
					segment.index === root.selectedIndex
				readonly property string label:
					typeof segment.modelData === "string" ?
					segment.modelData :
					(segment.modelData.label !== undefined ?
						segment.modelData.label : "")
				readonly property string icon:
					typeof segment.modelData === "object" &&
					segment.modelData.icon !== undefined ?
					segment.modelData.icon : ""

				width: root.segmentWidth
				height: root.height
				Accessible.role: Accessible.Button
				Accessible.name: segment.label
				Accessible.checkable: true
				Accessible.checked: segment.selected

				onClicked: {
					if (segment.selected &&
						root.selectionRequired)
						return;
					root.selectedIndex = segment.selected ?
						-1 : segment.index;
					root.selected(segment.index);
				}

				M3ESurface {
					anchors.fill: parent
					radius: 0
					topLeftRadius: segment.index === 0 ?
						root.cornerRadius : 0
					bottomLeftRadius: segment.index === 0 ?
						root.cornerRadius : 0
					topRightRadius: segment.index ===
						root.count - 1 ?
						root.cornerRadius : 0
					bottomRightRadius: segment.index ===
						root.count - 1 ?
						root.cornerRadius : 0
					color: segment.selected ?
						M3ETheme.colors.secondaryContainer :
						"transparent"
				}

				M3EStateLayer {
					anchors.fill: parent
					color: segment.selected ?
						M3ETheme.colors.onSecondaryContainer :
						M3ETheme.colors.onSurface
					pressed: segment.pressed
					hovered: segment.hovered
					focused: segment.focused && !segment.pressed
				}

				Rectangle {
					anchors.right: parent.right
					anchors.top: parent.top
					anchors.bottom: parent.bottom
					width: 1
					color: M3ETheme.colors.outline
					visible: segment.index < root.count - 1
				}

				Row {
					anchors.centerIn: parent
					spacing: 8

					M3EIcon {
						name: "check"
						size: 18
						color: M3ETheme.colors.onSecondaryContainer
						visible: segment.selected &&
							root.showCheckmark &&
							segment.icon === ""
						anchors.verticalCenter: parent.verticalCenter
					}

					M3EIcon {
						name: segment.icon
						size: 18
						color: segment.selected ?
							M3ETheme.colors.onSecondaryContainer :
							M3ETheme.colors.onSurface
						visible: segment.icon !== ""
						anchors.verticalCenter: parent.verticalCenter
					}

					M3EText {
						text: segment.label
						role: "labelLarge"
						color: segment.selected ?
							M3ETheme.colors.onSecondaryContainer :
							M3ETheme.colors.onSurface
						anchors.verticalCenter: parent.verticalCenter
					}
				}
			}
		}
	}
}
