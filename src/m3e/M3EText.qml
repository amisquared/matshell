import QtQuick

Text {
	id: root

	property string role: "bodyMedium"
	property bool emphasized: false
	property real fontSize: 0
	property real lineHeightSize: 0
	property real letterSpacingOverride: -999
	property int weightOverride: -1
	property real weightAxis: -1

	readonly property var typeStyle: M3ETheme.typeStyle(root.role)
	readonly property real resolvedSize:
		root.fontSize > 0 ? root.fontSize : root.typeStyle.size
	readonly property real resolvedLine:
		root.lineHeightSize > 0 ?
		root.lineHeightSize : root.typeStyle.line
	readonly property int resolvedWeight:
		root.weightOverride >= 0 ?
		root.weightOverride :
		Math.min(700, root.typeStyle.weight +
			(root.emphasized ? 100 : 0))
	readonly property var resolvedVariableAxes: {
		var axes = Object.assign({}, M3ETheme.fontVariableAxes, {
			"opsz": root.resolvedSize
		})
		axes["wght"] = root.weightAxis >= 0 ?
			root.weightAxis : root.resolvedWeight
		return axes
	}

	color: M3ETheme.colors.onSurface
	font.family: M3ETheme.fontFamily
	font.pixelSize: root.resolvedSize
	font.weight: root.weightAxis >= 0 ?
		Math.round(root.weightAxis) : root.resolvedWeight
	font.variableAxes: root.resolvedVariableAxes
	font.letterSpacing: root.letterSpacingOverride > -999 ?
		root.letterSpacingOverride : root.typeStyle.tracking
	lineHeightMode: Text.FixedHeight
	lineHeight: root.resolvedLine
	renderType: Text.NativeRendering
	wrapMode: Text.NoWrap
	Accessible.role: Accessible.StaticText
	Accessible.name: root.text

	Behavior on color {
		ColorAnimation {
			duration: M3ETheme.motion.short4
			easing.type: M3ETheme.motion.standard
		}
	}
}
