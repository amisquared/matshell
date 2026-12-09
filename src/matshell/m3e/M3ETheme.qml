pragma Singleton
import QtQuick
import "js/color.js" as ColorMath

QtObject {
	id: root

	// "light", "dark", or "auto". In auto mode bind systemDark to the
	// compositor's preference.
	property string mode: "light"
	property bool systemDark: false
	readonly property bool dark: root.mode === "dark" ||
		(root.mode === "auto" && root.systemDark)

	property color seedColor: "#6750A4"
	property real contrastLevel: 0
	property bool expressive: true
	property var customColors: null

	readonly property FontLoader uiFont: FontLoader {
		source: Qt.resolvedUrl(
			"fonts/GoogleSansFlex/GoogleSansFlex.ttf")
	}

	property string fontFamily: root.uiFont.status ===
		FontLoader.Ready ? root.uiFont.name : "Noto Sans"
	property var fontVariableAxes: ({})
	property string monoFontFamily: "Noto Sans Mono"
	property real iconWeight: 400
	property real iconGrade: 0
	property real iconOpticalSize: 24

	property var colors: ColorMath.scheme(
		root.seedColor, root.dark, root.contrastLevel)

	function buildColors() {
		return root.customColors !== null ?
			root.customColors :
			ColorMath.scheme(root.seedColor, root.dark,
				root.contrastLevel);
	}

	onSeedColorChanged: root.rebuildColors()
	onDarkChanged: root.rebuildColors()
	onContrastLevelChanged: root.rebuildColors()
	onCustomColorsChanged: root.rebuildColors()

	function rebuildColors() {
		root.colors = root.buildColors();
	}

	Component.onCompleted: root.rebuildColors()

	readonly property M3ETypography typography: M3ETypography {
		family: root.fontFamily
		monoFamily: root.monoFontFamily
	}

	readonly property M3EMotion motion: M3EMotion {}
	readonly property M3EShapeTokens shapes: M3EShapeTokens {}
	readonly property M3EElevationTokens elevation: M3EElevationTokens {}
	readonly property M3EStateTokens state: M3EStateTokens {}

	readonly property FontLoader iconFontRegular: FontLoader {
		source: Qt.resolvedUrl("fonts/MaterialSymbols_400Regular.ttf")
	}

	readonly property FontLoader iconFontFilled: FontLoader {
		source: Qt.resolvedUrl("fonts/MaterialSymbols_400Regular_Filled.ttf")
	}

	readonly property string iconFontFamily:
		root.iconFontRegular.status === FontLoader.Ready ?
		root.iconFontRegular.name : "Material Symbols"

	readonly property string iconFontFamilyFilled:
		root.iconFontFilled.status === FontLoader.Ready ?
		root.iconFontFilled.name : "Material Symbols Filled"

	function withOpacity(color, opacity) {
		if (typeof color === "string") {
			var text = color.trim();
			if (text.charAt(0) === "#") {
				text = text.substring(1);
				if (text.length === 3)
					text = text.charAt(0) + text.charAt(0) +
						text.charAt(1) + text.charAt(1) +
						text.charAt(2) + text.charAt(2);
				if (text.length === 6 || text.length === 8) {
					var value = parseInt(
						text.substring(0, 6), 16);
					if (!isNaN(value))
						return Qt.rgba(
							((value >> 16) & 255) / 255,
							((value >> 8) & 255) / 255,
							(value & 255) / 255,
							opacity);
				}
			}
		}
		return Qt.rgba(color.r, color.g, color.b, opacity);
	}

	function radius(shape) {
		return root.shapes.value(shape);
	}

	function typeStyle(name) {
		return root.typography.style(name);
	}
}
