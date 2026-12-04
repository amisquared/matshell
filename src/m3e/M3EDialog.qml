pragma ComponentBehavior: Bound
import QtQuick

Item {
	id: root

	property bool opened: false
	property string title: ""
	property string text: ""
	property string icon: ""
	property var actions: []
	property bool dismissOnScrim: true
	property bool closeOnAction: true
	property bool modal: true

	signal actionClicked(int index)
	signal closed()

	visible: root.opened
	z: 1000

	onOpenedChanged: {
		if (!root.opened)
			root.closed();
	}

	function open() {
		root.opened = true;
	}

	function close() {
		root.opened = false;
	}

	Rectangle {
		anchors.fill: parent
		color: M3ETheme.withOpacity(M3ETheme.colors.scrim, 0.32)
		visible: root.modal

		TapHandler {
			onTapped: {
				if (root.dismissOnScrim)
					root.close();
			}
		}
	}

	M3ESurface {
		id: card
		width: Math.min(560, parent.width - 48)
		height: content.implicitHeight + 48
		anchors.centerIn: parent
		radius: M3ETheme.shapes.extraLarge
		color: M3ETheme.colors.surfaceContainerHigh
		elevation: 3
		scale: root.opened ? 1 : 0.9
		opacity: root.opened ? 1 : 0

		Behavior on scale {
			SpringAnimation {
				spring: M3ETheme.motion.springDefault.spring
				damping: M3ETheme.motion.springDefault.damping
				mass: M3ETheme.motion.springDefault.mass
				epsilon: M3ETheme.motion.springDefault.epsilon
			}
		}
		Behavior on opacity {
			NumberAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}

		Column {
			id: content
			anchors.fill: parent
			anchors.margins: 24
			spacing: 16

			M3EIcon {
				name: root.icon
				size: 24
				color: M3ETheme.colors.secondary
				visible: root.icon !== ""
			}

			M3EText {
				text: root.title
				role: "headlineSmall"
				color: M3ETheme.colors.onSurface
				width: parent.width
				wrapMode: Text.Wrap
				visible: root.title !== ""
			}

			M3EText {
				text: root.text
				role: "bodyMedium"
				color: M3ETheme.colors.onSurfaceVariant
				width: parent.width
				wrapMode: Text.Wrap
				visible: root.text !== ""
			}

			Row {
				anchors.right: parent.right
				spacing: 8

				Repeater {
					model: root.actions

					delegate: M3EButton {
						required property var modelData
						required property int index

						text: modelData
						variant: "text"
						onClicked: {
							root.actionClicked(index);
							if (root.closeOnAction)
								root.close();
						}
					}
				}
			}
		}
	}
}
