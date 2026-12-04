import QtQuick

Item {
	id: root

	property real value: 0
	property bool indeterminate: false
	property color color: M3ETheme.colors.primary
	property color trackColor: M3ETheme.colors.surfaceContainerHighest
	property real thickness: 4
	property bool showTrack: true

	readonly property real fraction:
		Math.max(0, Math.min(1, root.value))

	implicitWidth: 200
	implicitHeight: root.thickness
	clip: true
	Accessible.role: Accessible.ProgressBar
	Accessible.name: root.indeterminate ? "Loading" :
		Math.round(root.fraction * 100) + "%"

	Rectangle {
		anchors.fill: parent
		radius: height / 2
		color: root.trackColor
		visible: root.showTrack && !root.indeterminate
	}

	Rectangle {
		id: determinateBar
		anchors.left: parent.left
		anchors.verticalCenter: parent.verticalCenter
		width: root.fraction * root.width
		height: root.thickness
		radius: height / 2
		color: root.color
		visible: !root.indeterminate

		Behavior on width {
			NumberAnimation {
				duration: M3ETheme.motion.medium2
				easing.type: M3ETheme.motion.standard
			}
		}
	}

	Rectangle {
		id: barOne
		width: root.width * 0.35
		height: root.thickness
		radius: height / 2
		color: root.color
		y: 0
		x: -width
		visible: root.indeterminate

		SequentialAnimation on x {
			running: root.indeterminate
			loops: Animation.Infinite
			NumberAnimation {
				from: -barOne.width
				to: root.width
				duration: 1100
				easing.type: M3ETheme.motion.emphasized
			}
		}
	}

	Rectangle {
		id: barTwo
		width: root.width * 0.25
		height: root.thickness
		radius: height / 2
		color: root.color
		y: 0
		x: -width
		visible: root.indeterminate

		SequentialAnimation on x {
			running: root.indeterminate
			loops: Animation.Infinite
			PauseAnimation { duration: 450 }
			NumberAnimation {
				from: -barTwo.width
				to: root.width
				duration: 1100
				easing.type: M3ETheme.motion.emphasized
			}
		}
	}
}
