import QtQuick
import QtQuick.Layouts

Item {
	id: root

	property bool opened: false
	property string message: ""
	property string actionText: ""
	property int duration: 4000
	property int maxWidth: 560
	property bool showClose: false
	property color containerColor: M3ETheme.colors.inverseSurface
	property color contentColor: M3ETheme.colors.inverseOnSurface
	property color actionColor: M3ETheme.colors.inversePrimary

	signal actionClicked()
	signal closed()

	readonly property bool hasAction: root.actionText !== ""
	implicitWidth: root.maxWidth
	implicitHeight: 48
	visible: root.opened
	opacity: root.opened ? 1 : 0
	z: 900

	Behavior on opacity {
		NumberAnimation {
			duration: M3ETheme.motion.short4
			easing.type: M3ETheme.motion.standard
		}
	}

	function open() {
		root.opened = true;
		hideTimer.restart();
	}

	function close() {
		root.opened = false;
		hideTimer.stop();
	}

	Timer {
		id: hideTimer
		interval: root.duration
		repeat: false
		onTriggered: root.close()
	}

	onOpenedChanged: {
		if (root.opened)
			hideTimer.restart();
		else {
			hideTimer.stop();
			root.closed();
		}
	}

	M3ESurface {
		anchors.fill: parent
		radius: M3ETheme.shapes.small
		color: root.containerColor
		elevation: 3
	}

	RowLayout {
		anchors.fill: parent
		anchors.leftMargin: 16
		anchors.rightMargin: 8
		spacing: 8

		M3EText {
			text: root.message
			role: "bodyMedium"
			color: root.contentColor
			Layout.fillWidth: true
			Layout.alignment: Qt.AlignVCenter
			elide: Text.ElideRight
		}

		M3EButton {
			id: actionButton
			visible: root.hasAction
			text: root.actionText
			variant: "text"
			useCustomColors: true
			containerColor: "transparent"
			contentColor: root.actionColor
			Layout.alignment: Qt.AlignVCenter
			onClicked: {
				root.actionClicked();
				root.close();
			}
		}

		M3EIconButton {
			id: closeButton
			visible: root.showClose
			icon: "close"
			size: "small"
			useCustomColors: true
			containerColor: "transparent"
			contentColor: root.contentColor
			Layout.alignment: Qt.AlignVCenter
			onClicked: root.close()
		}
	}
}
