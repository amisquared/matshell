import QtQuick

QtObject {
	id: root

	// Material 3 elevation levels. Values are tuned for RectangularShadow.
	readonly property var levels: [
		{ blur: 0, y: 0, alpha: 0.00, spread: 0 },
		{ blur: 3, y: 1, alpha: 0.20, spread: 0 },
		{ blur: 8, y: 2, alpha: 0.18, spread: 0 },
		{ blur: 12, y: 3, alpha: 0.16, spread: 0 },
		{ blur: 18, y: 4, alpha: 0.15, spread: 0 },
		{ blur: 24, y: 6, alpha: 0.14, spread: 0 }
	]

	function layer(level) {
		var index = Math.round(Math.max(0, Math.min(5, level)));
		return root.levels[index];
	}

	function blur(level) {
		return layer(level).blur;
	}

	function offsetY(level) {
		return layer(level).y;
	}

	function color(level) {
		return Qt.rgba(0, 0, 0, layer(level).alpha);
	}
}
