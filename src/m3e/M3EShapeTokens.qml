import QtQuick

QtObject {
	id: root

	readonly property real none: 0
	readonly property real extraSmall: 4
	readonly property real small: 8
	readonly property real medium: 12
	readonly property real large: 16
	readonly property real largeIncreased: 20
	readonly property real extraLarge: 28
	readonly property real extraLargeIncreased: 32
	readonly property real extraExtraLarge: 48
	readonly property real full: 999

	function value(name) {
		if (typeof name === "number")
			return name;
		var found = root[name];
		if (found !== undefined)
			return found;
		return root.medium;
	}
}
