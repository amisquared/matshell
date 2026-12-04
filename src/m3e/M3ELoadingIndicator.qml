import QtQuick

Item {
	id: root

	property real size: 48
	property color color: M3ETheme.colors.primary
	property bool running: true

	readonly property real shapeSize: root.size * 0.46

	implicitWidth: root.size
	implicitHeight: root.size
	Accessible.role: Accessible.ProgressBar
	Accessible.name: root.running ? "Loading" : "Idle"

	Item {
		anchors.centerIn: parent
		width: root.shapeSize
		height: root.shapeSize
		rotation: 0

		SequentialAnimation on rotation {
			running: root.running
			loops: Animation.Infinite
			NumberAnimation {
				from: 0
				to: 360
				duration: 900
				easing.type: Easing.Linear
			}
		}

		Rectangle {
			id: shape
			anchors.fill: parent
			radius: width / 2
			color: root.color
			scale: 1

			SequentialAnimation on radius {
				running: root.running
				loops: Animation.Infinite

				NumberAnimation {
					from: shape.width / 2
					to: shape.width / 7
					duration: 450
					easing.type: Easing.InOutCubic
				}
				NumberAnimation {
					from: shape.width / 7
					to: shape.width / 2
					duration: 450
					easing.type: Easing.InOutCubic
				}
			}

			SequentialAnimation on scale {
				running: root.running
				loops: Animation.Infinite

				NumberAnimation {
					from: 1
					to: 0.72
					duration: 450
					easing.type: Easing.InOutCubic
				}
				NumberAnimation {
					from: 0.72
					to: 1
					duration: 450
					easing.type: Easing.InOutCubic
				}
			}
		}
	}
}
