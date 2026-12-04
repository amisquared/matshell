pragma ComponentBehavior: Bound
import QtQuick

Item {
	id: root

	property bool opened: false
	property var model: []
	property int menuWidth: 256
	property bool closeOnSelect: true
	property bool showIcons: true
	property color containerColor:
		M3ETheme.colors.surfaceContainer
	property color textColor: M3ETheme.colors.onSurface
	property color iconColor: M3ETheme.colors.onSurfaceVariant

	signal triggered(int index)
	signal closed()

	width: root.menuWidth
	height: menuColumn.implicitHeight + 16
	visible: root.opened
	z: 1000
	Accessible.role: Accessible.PopupMenu
	Accessible.name: "Menu"

	function openAt(px, py) {
		root.x = px;
		root.y = py;
		root.opened = true;
	}

	function close() {
		if (!root.opened)
			return;
		root.opened = false;
		root.closed();
	}

	M3ESurface {
		anchors.fill: parent
		radius: M3ETheme.shapes.small
		color: root.containerColor
		elevation: 2
	}

	Column {
		id: menuColumn
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.top: parent.top
		anchors.margins: 8
		spacing: 0

		Repeater {
			model: root.model

			delegate: Item {
				id: entry

				required property var modelData
				required property int index

				readonly property bool isDivider:
					typeof entry.modelData === "object" &&
					entry.modelData.divider === true
				readonly property string label:
					typeof entry.modelData === "string" ?
					entry.modelData :
					(entry.modelData.label !== undefined ?
						entry.modelData.label : "")
				readonly property string icon:
					typeof entry.modelData === "object" &&
					entry.modelData.icon !== undefined ?
					entry.modelData.icon : ""
				readonly property string trailingText:
					typeof entry.modelData === "object" &&
					entry.modelData.trailingText !== undefined ?
					entry.modelData.trailingText : ""

				width: menuColumn.width
				height: entry.isDivider ? 9 : 48

				M3EDivider {
					anchors.verticalCenter: parent.verticalCenter
					width: parent.width
					visible: entry.isDivider
				}

				M3EButtonBase {
					anchors.fill: parent
					visible: !entry.isDivider
					enabled: entry.modelData === undefined ||
						entry.modelData.enabled === undefined ||
						entry.modelData.enabled !== false
					Accessible.name: entry.label
					onClicked: {
						root.triggered(entry.index);
						if (root.closeOnSelect)
							root.close();
					}

					M3EStateLayer {
						anchors.fill: parent
						radius: height / 2
						color: root.textColor
						pressed: parent.pressed
						hovered: parent.hovered
						focused: parent.focused
					}

					M3EIcon {
						id: menuIcon

						anchors.left: parent.left
						anchors.leftMargin: 12
						anchors.verticalCenter: parent.verticalCenter
						name: entry.icon
						size: 24
						color: root.iconColor
						visible: root.showIcons && entry.icon !== ""
					}

					M3EText {
						anchors.left: menuIcon.visible ?
							menuIcon.right : parent.left
						anchors.leftMargin: menuIcon.visible ? 12 : 16
						anchors.right: trailingItem.left
						anchors.rightMargin: 8
						anchors.verticalCenter: parent.verticalCenter
						text: entry.label
						role: "bodyLarge"
						color: root.textColor
						elide: Text.ElideRight
					}

					M3EText {
						id: trailingItem
						anchors.right: parent.right
						anchors.rightMargin: 16
						anchors.verticalCenter: parent.verticalCenter
						text: entry.trailingText
						role: "labelLarge"
						color: root.iconColor
						visible: entry.trailingText !== ""
					}
				}
			}
		}
	}
}
