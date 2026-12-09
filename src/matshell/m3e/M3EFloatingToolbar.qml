import QtQuick

Item {
	id: root

	property int spacing: 4
	property int padding: 8
	property color containerColor:
		M3ETheme.colors.surfaceContainer
	property int elevationLevel: 3
	property string shape: "full"

	default property alias content: toolbarRow.data

	implicitWidth: toolbarRow.implicitWidth + root.padding * 2
	implicitHeight: 64

	M3ESurface {
		anchors.fill: parent
		radius: M3ETheme.radius(root.shape)
		color: root.containerColor
		elevation: root.elevationLevel
	}

	Row {
		id: toolbarRow
		anchors.centerIn: parent
		spacing: root.spacing
	}
}
