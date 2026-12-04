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

	property string fontFamily: "Noto Sans"
	property string monoFontFamily: "Noto Sans Mono"
	property real iconWeight: 400
	property real iconGrade: 0
	property real iconOpticalSize: 24

	readonly property var colors: root.customColors !== null ?
		root.customColors : ColorMath.scheme(
			root.seedColor, root.dark, root.contrastLevel)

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
		return Qt.rgba(color.r, color.g, color.b, opacity);
	}

	function radius(shape) {
		return root.shapes.value(shape);
	}

	function typeStyle(name) {
		return root.typography.style(name);
	}
}
