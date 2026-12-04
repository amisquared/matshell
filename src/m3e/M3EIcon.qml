import QtQuick
import "js/icons.js" as Icons

Item {
	id: root

	property string name: ""
	property string glyph: ""
	property real size: 24
	property color color: M3ETheme.colors.onSurface
	property bool filled: false
	property real weight: M3ETheme.iconWeight
	property real grade: M3ETheme.iconGrade
	property real opticalSize: M3ETheme.iconOpticalSize
	property string fontFamily: root.filled ?
		M3ETheme.iconFontFamilyFilled : M3ETheme.iconFontFamily

	implicitWidth: root.size
	implicitHeight: root.size
	Accessible.role: Accessible.Graphic
	Accessible.name: root.name

	Text {
		anchors.fill: parent
		text: root.glyph !== "" ? root.glyph : Icons.glyph(root.name)
		color: root.color
		font.family: root.fontFamily
		font.pixelSize: root.size
		font.weight: root.weight
		font.letterSpacing: 0
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		textFormat: Text.PlainText
		renderType: Text.NativeRendering
		wrapMode: Text.NoWrap

		Behavior on color {
			ColorAnimation {
				duration: M3ETheme.motion.short4
				easing.type: M3ETheme.motion.standard
			}
		}
	}
}
