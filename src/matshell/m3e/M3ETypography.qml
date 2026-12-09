import QtQuick

QtObject {
	id: root

	property string family: "Noto Sans"
	property string monoFamily: "Noto Sans Mono"

	readonly property var displayLarge: ({
		size: 57, line: 64, weight: 400, tracking: -0.25
	})
	readonly property var displayMedium: ({
		size: 45, line: 52, weight: 400, tracking: 0.0
	})
	readonly property var displaySmall: ({
		size: 36, line: 44, weight: 400, tracking: 0.0
	})

	readonly property var headlineLarge: ({
		size: 32, line: 40, weight: 400, tracking: 0.0
	})
	readonly property var headlineMedium: ({
		size: 28, line: 36, weight: 400, tracking: 0.0
	})
	readonly property var headlineSmall: ({
		size: 24, line: 32, weight: 400, tracking: 0.0
	})

	readonly property var titleLarge: ({
		size: 22, line: 28, weight: 500, tracking: 0.0
	})
	readonly property var titleMedium: ({
		size: 16, line: 24, weight: 500, tracking: 0.15
	})
	readonly property var titleSmall: ({
		size: 14, line: 20, weight: 500, tracking: 0.1
	})

	readonly property var labelLarge: ({
		size: 14, line: 20, weight: 500, tracking: 0.1
	})
	readonly property var labelMedium: ({
		size: 12, line: 16, weight: 500, tracking: 0.5
	})
	readonly property var labelSmall: ({
		size: 11, line: 16, weight: 500, tracking: 0.5
	})

	readonly property var bodyLarge: ({
		size: 16, line: 24, weight: 400, tracking: 0.5
	})
	readonly property var bodyMedium: ({
		size: 14, line: 20, weight: 400, tracking: 0.25
	})
	readonly property var bodySmall: ({
		size: 12, line: 16, weight: 400, tracking: 0.4
	})

	function style(name) {
		var value = root[name];
		return value !== undefined ? value : root.bodyMedium;
	}

	function font(name, pixelSize) {
		var value = style(name);
		return Qt.font({
			family: root.family,
			pixelSize: pixelSize !== undefined ? pixelSize : value.size,
			weight: value.weight,
			letterSpacing: value.tracking
		});
	}
}
