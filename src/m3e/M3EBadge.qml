import QtQuick

Item {
	id: root

	property int count: 0
	property int max: 99
	property bool dot: false
	property bool showZero: false
	property color color: M3ETheme.colors.error
	property color textColor: M3ETheme.colors.onError

	readonly property bool active: root.dot || root.count > 0 ||
		root.showZero
	readonly property string label:
		root.count > root.max ? root.max + "+" : String(root.count)

	implicitWidth: root.dot ? 8 :
		Math.max(16, badgeText.implicitWidth + 8)
	implicitHeight: root.dot ? 8 : 16
	visible: root.active
	Accessible.role: Accessible.StaticText
	Accessible.name: root.dot ? "" : root.label

	Rectangle {
		anchors.fill: parent
		radius: height / 2
		color: root.color
	}

	M3EText {
		id: badgeText
		anchors.centerIn: parent
		text: root.label
		role: "labelSmall"
		fontSize: 10
		lineHeightSize: 12
		color: root.textColor
		visible: !root.dot
	}
}
