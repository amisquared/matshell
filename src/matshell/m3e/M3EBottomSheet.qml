import QtQuick

Item {
	id: root

	property bool opened: false
	property string title: ""
	property real sheetHeight: 320
	property bool modal: true
	property bool dismissOnScrim: true
	property bool showDragHandle: true
	property real maxWidth: 640
	property color containerColor:
		M3ETheme.colors.surfaceContainerLow

	signal closed()

	default property alias content: contentItem.data

	visible: true
	z: 950
	enabled: root.opened

	function open() {
		root.opened = true;
	}

	function close() {
		root.opened = false;
	}

	onOpenedChanged: {
		if (!root.opened)
			root.closed();
	}

	Rectangle {
		anchors.fill: parent
		color: M3ETheme.withOpacity(M3ETheme.colors.scrim, 0.32)
		opacity: root.opened ? 1 : 0
		visible: root.modal
		enabled: root.opened

		Behavior on opacity {
			NumberAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}

		TapHandler {
			onTapped: {
				if (root.dismissOnScrim)
					root.close();
			}
		}
	}

	M3ESurface {
		id: sheet
		width: Math.min(root.maxWidth, parent.width)
		height: root.sheetHeight
		anchors.horizontalCenter: parent.horizontalCenter
		y: root.opened ? parent.height - height : parent.height
		radius: 0
		topLeftRadius: M3ETheme.shapes.extraLarge
		topRightRadius: M3ETheme.shapes.extraLarge
		color: root.containerColor
		elevation: 1

		Behavior on y {
			SpringAnimation {
				spring: M3ETheme.motion.springDefault.spring
				damping: M3ETheme.motion.springDefault.damping
				mass: M3ETheme.motion.springDefault.mass
				epsilon: M3ETheme.motion.springDefault.epsilon
			}
		}

		Rectangle {
			visible: root.showDragHandle
			width: 32
			height: 4
			radius: 2
			color: M3ETheme.colors.onSurfaceVariant
			opacity: 0.4
			anchors.horizontalCenter: parent.horizontalCenter
			y: 8
		}

		M3EText {
			text: root.title
			role: "titleLarge"
			color: M3ETheme.colors.onSurface
			anchors.left: parent.left
			anchors.right: parent.right
			anchors.leftMargin: 24
			anchors.rightMargin: 24
			anchors.top: parent.top
			anchors.topMargin: 28
			visible: root.title !== ""
			elide: Text.ElideRight
		}

		Item {
			id: contentItem
			anchors.fill: parent
			anchors.leftMargin: 24
			anchors.rightMargin: 24
			anchors.bottomMargin: 24
			anchors.topMargin: root.title !== "" ? 64 : 24
		}
	}
}
