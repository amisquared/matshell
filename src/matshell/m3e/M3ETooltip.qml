import QtQuick

Rectangle {
	id: root

	property string text: ""
	property bool shown: false
	property string placement: "top"
	property int gap: 8

	implicitWidth: tooltipText.implicitWidth + 16
	implicitHeight: 28
	width: implicitWidth
	height: implicitHeight
	radius: 4
	color: M3ETheme.colors.inverseSurface
	visible: root.shown && root.text !== ""
	z: 1000
	Accessible.role: Accessible.ToolTip
	Accessible.name: root.text

	x: (parent.width - width) / 2
	y: root.placement === "bottom" ?
		parent.height + root.gap : -height - root.gap

	M3EText {
		id: tooltipText
		anchors.centerIn: parent
		text: root.text
		role: "labelSmall"
		color: M3ETheme.colors.inverseOnSurface
	}
}
