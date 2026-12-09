pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
	id: root

	property var actions: []
	property string fabIcon: ""
	property string fabVariant: "primary"
	property color containerColor: M3ETheme.colors.surfaceContainer
	property color actionColor: M3ETheme.colors.onSurfaceVariant

	signal actionClicked(int index)
	signal fabClicked()

	implicitHeight: 80
	color: root.containerColor
	radius: 0

	Row {
		anchors.left: parent.left
		anchors.leftMargin: 8
		anchors.verticalCenter: parent.verticalCenter
		spacing: 0

		Repeater {
			model: root.actions

			delegate: M3EIconButton {
				required property var modelData
				required property int index

				icon: modelData
				useCustomColors: true
				contentColor: root.actionColor
				onClicked: root.actionClicked(index)
			}
		}
	}

	M3EFab {
		visible: root.fabIcon !== ""
		icon: root.fabIcon
		variant: root.fabVariant
		anchors.right: parent.right
		anchors.rightMargin: 16
		anchors.verticalCenter: parent.verticalCenter
		onClicked: root.fabClicked()
	}
}
