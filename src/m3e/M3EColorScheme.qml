import QtQuick
import "js/color.js" as ColorMath

QtObject {
	id: root

	property bool dark: false
	property color seedColor: "#6750A4"
	property real contrastLevel: 0
	property bool expressive: true

	readonly property var tokens: ColorMath.scheme(
		root.seedColor, root.dark, root.contrastLevel)
	readonly property var colors: root.tokens

	function color(role) {
		return root.tokens[role];
	}

	function withAlpha(role, alpha) {
		return ColorMath.withAlpha(root.color(role), alpha);
	}
}
