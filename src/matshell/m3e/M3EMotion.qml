import QtQuick

QtObject {
	id: root

	// Duration tokens, milliseconds.
	readonly property int short1: 50
	readonly property int short2: 100
	readonly property int short3: 150
	readonly property int short4: 200
	readonly property int medium1: 250
	readonly property int medium2: 300
	readonly property int medium3: 350
	readonly property int medium4: 400
	readonly property int long1: 450
	readonly property int long2: 500
	readonly property int long3: 550
	readonly property int long4: 600
	readonly property int extraLong1: 700
	readonly property int extraLong2: 800
	readonly property int extraLong3: 900
	readonly property int extraLong4: 1000

	// Easing tokens.
	readonly property int standard: Easing.OutCubic
	readonly property int emphasized: Easing.InOutCubic
	readonly property int decelerate: Easing.OutQuart
	readonly property int accelerate: Easing.InCubic
	readonly property int linear: Easing.Linear
	readonly property int expressive: Easing.OutBack

	// Spring tokens, for SpringAnimation.
	readonly property var springFast: ({
		spring: 4.5, damping: 0.42, mass: 1.0, epsilon: 0.001
	})
	readonly property var springDefault: ({
		spring: 3.2, damping: 0.36, mass: 1.0, epsilon: 0.001
	})
	readonly property var springSlow: ({
		spring: 2.2, damping: 0.30, mass: 1.0, epsilon: 0.001
	})
	readonly property var springSnappy: ({
		spring: 6.0, damping: 0.50, mass: 1.0, epsilon: 0.001
	})

	function duration(token) {
		var value = root[token];
		return value !== undefined ? value : root.medium2;
	}
}
