import QtQuick

Item {
	id: root

	property bool vertical: false
	property real thickness: 1
	property real inset: 0
	property color color: M3ETheme.colors.outlineVariant
	property real radius: 0

	implicitWidth: root.vertical ? root.thickness : 0
	implicitHeight: root.vertical ? 0 : root.thickness

	Rectangle {
		x: root.vertical ? 0 : root.inset
		y: root.vertical ? root.inset : 0
		width: root.vertical ? root.thickness :
			Math.max(0, root.width - root.inset * 2)
		height: root.vertical ?
			Math.max(0, root.height - root.inset * 2) : root.thickness
		color: root.color
		radius: root.radius
	}
}
