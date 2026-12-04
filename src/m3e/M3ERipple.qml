import QtQuick

Item {
	id: root

	property color color: M3ETheme.colors.onSurface
	property real pressX: width / 2
	property real pressY: height / 2
	property color rippleColor: M3ETheme.withOpacity(root.color, 0.20)
	property int duration: 520
	readonly property real maxRadius:
		Math.sqrt(root.width * root.width + root.height * root.height)

	clip: true
	visible: false

	function burst(x, y) {
		root.pressX = x;
		root.pressY = y;
		root.visible = true;
		wave.width = 0;
		wave.height = 0;
		wave.opacity = 1;
		grow.restart();
	}

	function stop() {
		grow.stop();
		root.visible = false;
	}

	Rectangle {
		id: wave
		x: root.pressX - width / 2
		y: root.pressY - height / 2
		width: 0
		height: width
		radius: width / 2
		color: root.rippleColor
		opacity: 0
		antialiasing: true
	}

	ParallelAnimation {
		id: grow

		NumberAnimation {
			target: wave
			property: "width"
			from: 0
			to: root.maxRadius * 2
			duration: root.duration
			easing.type: M3ETheme.motion.decelerate
		}

		NumberAnimation {
			target: wave
			property: "height"
			from: 0
			to: root.maxRadius * 2
			duration: root.duration
			easing.type: M3ETheme.motion.decelerate
		}

		NumberAnimation {
			target: wave
			property: "opacity"
			from: 1
			to: 0
			duration: root.duration
			easing.type: M3ETheme.motion.standard
		}

		onFinished: root.visible = false
	}
}
